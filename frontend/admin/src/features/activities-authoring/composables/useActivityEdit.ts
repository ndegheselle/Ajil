import { useAlert } from '@chapelure/ui/alerts/useAlert';
import { useOneFile } from '@chapelure/ui/files/useFiles';
import { useSubmit } from '@chapelure/ui/forms/useSubmit';
import { rangeLabel } from '@chapelure/ui/inputs/range';
import { optionsFor, optionsOf, valuesOf, type Option } from '@chapelure/ui/inputs/selection';
import { activitiesApi as activities } from '@features/activities/api/activities.api';
import {
    ActivityLocation,
    ActivityPractice,
    ActivitySeason,
    columnOf,
    rangeEndOf,
    timingOf,
    tipsOf,
    type ActivityAudience,
    type ActivityData,
    type RangeEnd,
    type SafetyInstructionData,
} from '@features/activities/models/activity';
import type { ActivityMaterialData, MaterialData } from '@features/activities/models/material';
import type { ActivityStepData, ActivityTipData, StepKind } from '@features/activities/models/step';
import { tagOptions, type ActivityTagData } from '@features/activities/models/tag';
import type { ActivityWorkshopData } from '@features/activities/models/workshop';
import { commentsApi } from '@features/activities-authoring/api/comments.api';
import { materialCatalogueApi } from '@features/activities-authoring/api/materials.api';
import { referencesApi } from '@features/activities-authoring/api/references.api';
import { saveApi } from '@features/activities-authoring/api/save.api';
import {
    activityWrites,
    createEmptyActivity,
    putById,
    stateTransition,
} from '@features/activities-authoring/models/activity.edit';
import {
    canCreateMaterial,
    createCatalogueMaterial,
    createMaterialLink,
    editsAfterPicking,
    materialSuggestions,
    NO_CATALOGUE_EDITS,
    withoutMaterial,
    type CatalogueEdits,
} from '@features/activities-authoring/models/material.edit';
import type { ActivityCommentData } from '@features/activities-authoring/models/comment';
import { createEmptyStep, placeStep, setupStepsOf } from '@features/activities-authoring/models/step.edit';
import { createEmptyWorkshop, withoutWorkshop } from '@features/activities-authoring/models/workshop.edit';
import { routesNames } from '@features/activities-authoring/routes';
import { useAuth } from '@features/user/composables/useAuth';
import { computed, onMounted, ref, shallowRef, toRaw, watch, type Ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

/**
 * The activity the edit form is bound to, and what saving it does. Nothing is written before the
 * save — not the activity when it is new, not a step, a file, a material or a workshop: the form
 * holds them all, and the save sends them as one batch that lands whole or not at all.
 *
 * `activity` is never null, so the form can `v-model` straight onto it: an empty activity stands
 * in until the real one arrives.
 */
export function useActivityEdit() {
    const route = useRoute();
    const router = useRouter();
    const alert = useAlert();
    const { t } = useI18n();
    const { currentId } = useAuth();

    const activity = ref<ActivityData>(createEmptyActivity());

    /** The activity as it was read, which the save compares against. Null for one never saved. */
    const original = shallowRef<ActivityData | null>(null);
    const isNew = computed(() => original.value === null);

    /** What this edit changes in the catalogue. The save writes what a link still uses. */
    const catalogueEdits = shallowRef<CatalogueEdits>(NO_CATALOGUE_EDITS);

    /** A cover picked for the activity. The save uploads it in place of the stored one. */
    const { files: coverFiles, update: pickCover } = useOneFile();

    const isChangingState = ref(false);

    /** What users said of the activity once they ran it. Read only, and none for a new one. */
    const comments = shallowRef<ActivityCommentData[]>([]);

    watch(
        () => route.params.id,
        async (id) => {
            catalogueEdits.value = NO_CATALOGUE_EDITS;
            coverFiles.value = [];
            comments.value = [];

            if (typeof id !== 'string') {
                original.value = null;
                activity.value = { ...createEmptyActivity(), id: saveApi.newId(), user: currentId() };
                return;
            }

            const read = await activities.getById(id);
            if (!read) {
                alert.error(t('activities.authoring.notFound'));
                await router.replace({ name: routesNames.all });
                return;
            }

            original.value = structuredClone(read);
            activity.value = read;
            comments.value = await commentsApi.ofActivity(id);
        },
        { immediate: true },
    );

    /**
     * A blank step for the modal to fill in, a free one unless `kind` says otherwise. It joins
     * the activity when the modal is confirmed.
     */
    function newStep(kind?: StepKind): ActivityStepData {
        return createEmptyStep(saveApi.newId(), activity.value.id, kind);
    }

    /** Take in a step the modal confirmed, where `placeStep` puts it. */
    function putStep(step: ActivityStepData) {
        activity.value.steps = placeStep(activity.value.steps, step);
    }

    /** Take a step off. The save deletes it, once the activity no longer lists it. */
    function removeStep(step: ActivityStepData) {
        activity.value.steps = activity.value.steps.filter(current => current.id !== step.id);
    }

    /** List a catalogue material, with no quantity yet. Another activity's own becomes common on save. */
    function addMaterial(material: MaterialData) {
        const link = createMaterialLink(saveApi.newId(), activity.value.id, material);
        activity.value.materials = [...activity.value.materials, link];
        catalogueEdits.value = editsAfterPicking(catalogueEdits.value, material, activity.value.id);
    }

    /** Add a name the catalogue does not have, as this activity's own, and list it. The save creates both. */
    function createMaterial(name: string) {
        const material = createCatalogueMaterial(saveApi.newId(), name, activity.value.id);
        catalogueEdits.value = { ...catalogueEdits.value, created: [...catalogueEdits.value.created, material] };
        addMaterial(material);
    }

    /**
     * Take a material off this activity, and off every step and workshop that recalled it. The
     * save deletes the link; the catalogue material stays for the next activity.
     */
    function removeMaterial(material: ActivityMaterialData) {
        activity.value = withoutMaterial(activity.value, material.id);
    }

    /** A blank workshop for the modal to fill in, as `newStep`. */
    function newWorkshop(): ActivityWorkshopData {
        return createEmptyWorkshop(saveApi.newId(), activity.value.id, t('activities.workshops.untitled'));
    }

    function putWorkshop(workshop: ActivityWorkshopData) {
        activity.value.workshops = putById(activity.value.workshops, workshop);
    }

    /** Take a station off, and off every step naming it. The save deletes it. */
    function removeWorkshop(workshop: ActivityWorkshopData) {
        activity.value = withoutWorkshop(activity.value, workshop.id);
    }

    /**
     * One bound of the audience, as the slider binds it, over the field that stores it — the
     * slider's unset is `null`, the field's is 0.
     */
    function rangeEnd(bound: keyof Pick<ActivityAudience, 'ageMin' | 'ageMax' | 'participantsMin' | 'participantsMax'>) {
        return computed<RangeEnd>({
            get: () => rangeEndOf(activity.value.audience[bound]),
            set: value => { activity.value.audience[bound] = columnOf(value); },
        });
    }

    const ageMin = rangeEnd('ageMin');
    const ageMax = rangeEnd('ageMax');
    const ageLabel = computed(() => rangeLabel(ageMin.value, ageMax.value));

    const participantsMin = rangeEnd('participantsMin');
    const participantsMax = rangeEnd('participantsMax');
    const participantsLabel = computed(() => rangeLabel(participantsMin.value, participantsMax.value));

    /**
     * A multi-valued field, as a `MultiSelect` binds it: every value as a translated option, and
     * the picked options over the values the field stores.
     */
    function multiSelectBinding<V extends string>(values: V[], labelKey: string, read: () => V[], write: (values: V[]) => void) {
        const options = computed(() => optionsOf(values, value => t(`${labelKey}.${value}`)));
        const picked = computed<Option<V>[]>({
            get: () => optionsFor(options.value, read()),
            set: picked => write(valuesOf(picked)),
        });
        return { options, picked };
    }

    const { options: practiceOptions, picked: practices } = multiSelectBinding(
        Object.values(ActivityPractice), 'activities.practice',
        () => activity.value.classification.practices,
        values => { activity.value.classification.practices = values; },
    );
    const { options: seasonOptions, picked: seasons } = multiSelectBinding(
        Object.values(ActivitySeason), 'activities.season',
        () => activity.value.place.seasons,
        values => { activity.value.place.seasons = values; },
    );
    const { options: locationOptions, picked: locations } = multiSelectBinding(
        Object.values(ActivityLocation), 'activities.location',
        () => activity.value.place.locations,
        values => { activity.value.place.locations = values; },
    );

    const timing = computed(() => timingOf(activity.value));

    /** The steps preparing the game: the *Installation* tab. */
    const setupSteps = computed(() => setupStepsOf(activity.value.steps));

    /** The tips the steps give, shown under *Conseils* beside the safety instructions. */
    const stepTips = computed(() => tipsOf(activity.value));

    /** Where the state button takes this activity, and what the button reads. */
    const transition = computed(() => stateTransition(activity.value.state));

    /**
     * Publish the activity, or put it back to draft. Writes the state and nothing else, so what
     * is typed into the form stays unsaved and still on screen. Failures alert rather than going
     * through `errors`: no field on the form stands for the state.
     *
     * Not for a new activity: there is no record yet to write the state to.
     */
    async function changeState() {
        if (isChangingState.value || isNew.value) return;

        const { to } = transition.value;

        isChangingState.value = true;
        try {
            await activities.update(activity.value.id, { state: to });
            activity.value.state = to;
            alert.success(t('data.updated'));
        } catch {
            alert.error(t('validation.errors.default'));
        } finally {
            isChangingState.value = false;
        }
    }

    const { isLoading, errors, submit } = useSubmit(async () => {
        const [cover] = coverFiles.value;
        const writes = activityWrites(original.value, toRaw(activity.value), catalogueEdits.value, cover);
        await saveApi.send(writes);

        alert.success(t(isNew.value ? 'data.created' : 'data.updated'));
        router.push({ name: routesNames.all });
    });

    return {
        activity,
        isNew,
        isLoading,
        isChangingState,
        transition,
        comments,
        coverFiles,
        pickCover,
        ageMin,
        ageMax,
        ageLabel,
        participantsMin,
        participantsMax,
        participantsLabel,
        practiceOptions,
        practices,
        seasonOptions,
        seasons,
        locationOptions,
        locations,
        timing,
        setupSteps,
        stepTips,
        errors,
        save: submit,
        changeState,
        newStep,
        putStep,
        removeStep,
        addMaterial,
        createMaterial,
        removeMaterial,
        newWorkshop,
        putWorkshop,
        removeWorkshop,
    };
}

/**
 * The reference data the form links: every tag, as each kind's picker offers them, every safety
 * instruction and every tip. Picking only changes the activity: the links are written with the
 * rest of the form, on save.
 */
export function useReferenceOptions() {
    const known = ref<ActivityTagData[]>([]);
    const safetyInstructions = ref<SafetyInstructionData[]>([]);
    const tips = ref<ActivityTipData[]>([]);

    onMounted(async () => {
        const references = await referencesApi.getAll();
        known.value = references.tags;
        safetyInstructions.value = references.safetyInstructions;
        tips.value = references.tips;
    });

    return { tagOptions: computed(() => tagOptions(known.value)), safetyInstructions, tips };
}

/**
 * The catalogue materials to offer while typing one, and whether what is typed is a new name.
 *
 * @param selected the activity's materials
 * @param activity the activity's id: another activity's own materials are not offered to it
 */
export function useMaterialCatalogue(selected: Ref<ActivityMaterialData[]>, activity: () => string) {
    const known = ref<MaterialData[]>([]);
    const search = ref('');

    const suggestions = computed(() => materialSuggestions(known.value, selected.value, search.value, activity()));
    const isNewName = computed(() => canCreateMaterial(search.value, known.value, selected.value));

    onMounted(async () => {
        known.value = await materialCatalogueApi.getAll();
    });

    return { search, suggestions, isNewName };
}
