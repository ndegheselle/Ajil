import {
    createFilter,
    createGroup,
    FilterOperator,
    removeEmptyFilters,
    type BaseEntity,
    type FieldErrors,
    type FilterGroup,
} from "@chapelure/core";
import { ActivityState, SUMMARY_MAX_LENGTH, type ActivityData } from "@features/activities/models/activity";
import type { ActivityFileData } from "@features/activities/models/file";
import type { ActivityMaterialData, MaterialData } from "@features/activities/models/material";
import { NO_CATALOGUE_EDITS, type CatalogueEdits } from "@features/activities-authoring/models/material.edit";
import type { ActivityStepData } from "@features/activities/models/step";
import type { ActivityWorkshopData } from "@features/activities/models/workshop";

/**
 * The activity seen from its author's side: the blank one a new activity starts from, what the
 * form binds through, which activities the list shows, the one transition the editor offers and
 * what publishing checks, and the writes a save comes down to.
 */

// ── The blank activity ──────────────────────────────────────────────────────────────────────

/**
 * A blank activity: what a new one starts from, and what the edit form binds to until the real
 * record arrives. Every family is there, empty, so the form can bind into any of them.
 */
export function createEmptyActivity(): ActivityData {
    // Typed as what the author fills in, so every family is checked; the record fills in the rest.
    const blank: Omit<ActivityData, 'id' | 'created' | 'updated' | 'collectionId' | 'collectionName' | 'user' | 'visual'> = {
        name: "",
        summary: "",
        description: "",
        state: ActivityState.DRAFT,
        visualUrl: "",
        visualBrief: "",
        sourceId: "",
        notes: "",
        classification: { format: null, themes: [] },
        imaginary: { rule: null, universes: [] },
        audience: {
            ageMin: 0,
            ageMax: 0,
            participantsMin: 0,
            participantsMax: 0,
            childrenPace: null,
        },
        supervision: { hostsRequired: 0 },
        place: { indoor: false, outdoor: false, seasons: [] },
        safety: { instructions: [] },
        pedagogy: { goals: [] },
        steps: [],
        materials: [],
        workshops: [],
        documents: [],
    };

    // The id is chosen once the form knows whether it creates or edits: blank until then, not
    // missing, since the form hands it down while the activity loads.
    return { ...blank, id: '' } as ActivityData;
}

// ── The form ────────────────────────────────────────────────────────────────────────────────

/** How far the age slider goes. An end left at its edge is unset: no limit on that side. */
export const AGE_BOUNDS = { floor: 0, ceiling: 18 };

/** How far the participants slider goes. */
export const PARTICIPANTS_BOUNDS = { floor: 1, ceiling: 30 };

// ── Publishing ──────────────────────────────────────────────────────────────────────────────

/** What publishing has to say about an activity, as translation keys. */
export interface PublicationCheck {
    /** Why it cannot be published, or `null` when it can. */
    refusal: string | null;
    /** What to tell the author once it is published. It does not stop the publication. */
    warning: string | null;
}

/** PUB-02: a summary that is too long refuses the publication, an empty one is only pointed out. */
export function checkPublication({ summary }: Pick<ActivityData, 'summary'>): PublicationCheck {
    return {
        refusal: summary.length > SUMMARY_MAX_LENGTH ? 'activities.authoring.publication.summaryTooLong' : null,
        warning: summary.trim() === '' ? 'activities.authoring.publication.summaryEmpty' : null,
    };
}

// ── The authoring list ──────────────────────────────────────────────────────────────────────

/** A state to narrow the authoring list to, or `null` for every one of them. */
export type ActivityStateFilter = ActivityData['state'] | null;

/** The tabs above the authoring list, in display order. `label` is a translation key. */
export const authoredStateTabs: { label: string, value: ActivityStateFilter }[] = [
    { label: 'activities.authoring.states.all', value: null },
    { label: 'activities.authoring.states.DRAFT', value: ActivityState.DRAFT },
    { label: 'activities.authoring.states.PUBLISHED', value: ActivityState.PUBLISHED },
];

/**
 * What the authoring list asks for, narrowed to one state when a tab other than "all" is picked.
 * `null` drops the filter entirely, so the "all" tab and a chosen one take the same path.
 *
 * Not scoped to the signed-in author: for now everybody may edit every activity.
 */
export function buildAuthoredFilters(state: ActivityStateFilter): FilterGroup<ActivityData> {
    const byState = createFilter<ActivityData>({ key: 'state', value: state, operator: FilterOperator.Equals });
    const group = createGroup<ActivityData>({ filters: [byState] });
    return removeEmptyFilters(group);
}

// ── The state button ────────────────────────────────────────────────────────────────────────

/** Where the state button sends an activity, and what to call the button. */
export interface StateTransition {
    to: ActivityData['state'];
    label: string;
}

/**
 * The move the state button makes, and the label for it — both together, so a button never reads
 * "Publish" over a click that writes `DRAFT`.
 *
 * Anything not already published offers the forward move, rather than matching `DRAFT` exactly:
 * a state the enum grows later should still be publishable.
 */
export function stateTransition(state: ActivityData['state']): StateTransition {
    return state === ActivityState.PUBLISHED
        ? { to: ActivityState.DRAFT, label: 'activities.authoring.unpublish' }
        : { to: ActivityState.PUBLISHED, label: 'activities.authoring.publish' };
}

// ── Its lists ───────────────────────────────────────────────────────────────────────────────

/** The list with `item` in it: in place of the one sharing its id, or added at the end. */
export function putById<T extends BaseEntity>(items: T[], item: T): T[] {
    return items.some(current => current.id === item.id)
        ? items.map(current => current.id === item.id ? item : current)
        : [...items, item];
}

// ── Saving ──────────────────────────────────────────────────────────────────────────────────

/** The records an activity is made of, by the name a write gives them. */
export interface ActivityRecords {
    /** A name added to the catalogue while editing. */
    catalogue: MaterialData;
    activity: ActivityData;
    material: ActivityMaterialData;
    step: ActivityStepData;
    /** A step's resource, or the activity's document. */
    file: ActivityFileData;
    workshop: ActivityWorkshopData;
}

type RecordName = keyof ActivityRecords;

type Write<K extends RecordName> =
    | { record: K; kind: 'create'; data: ActivityRecords[K] }
    | { record: K; kind: 'update'; id: string; data: Partial<ActivityRecords[K]> }
    | { record: K; kind: 'remove'; id: string };

/** One write of a save. A save is a list of them, sent in order as one batch. */
export type ActivityWrite =
    | Write<'catalogue'>
    | Write<'material'>
    | Write<'step'>
    | Write<'file'>
    | Write<'workshop'>
    | (Write<'activity'> & { visual?: File });

/**
 * Every write that turns `original` into `edited`, in the one order the backend takes them —
 * each write may only point at records that exist by then. Every record points at the one holding
 * it, and none lists its own (ADR 0041):
 *
 * - A new activity is created first: everything else points at it.
 * - A station comes before the steps, since a step may name it.
 * - A step's place in the list is its `order`: placing or moving one rewrites the order of those
 *   after it.
 * - A file points at the activity, and at the step whose list holds it, or at none when it is
 *   one of the activity's documents: it is written once they exist, with its upload when new.
 * - A step deleted takes its files with it, so only the files dropped from a step that stays, or
 *   from the documents, are deleted: deleting one already gone would fail the whole batch.
 *
 * A record is new when `original` does not hold it, gone when `edited` does not, and updated only
 * when it changed.
 *
 * @param original the activity as it was read, or null for one never saved
 * @param edited the activity as the form holds it, each new record under the id to create it with
 * @param catalogue the catalogue's changes while editing: the names added, and the other activities'
 *                  materials picked, made common. Only the ones a link still uses are written: the
 *                  rest were picked and then taken off again
 * @param visual a cover to store with the activity
 */
export function activityWrites(
    original: ActivityData | null,
    edited: ActivityData,
    catalogue: CatalogueEdits = NO_CATALOGUE_EDITS,
    visual?: File,
): ActivityWrite[] {
    const before = original ?? { ...edited, steps: [], materials: [], workshops: [], documents: [] };

    const linked = new Set(edited.materials.map(link => link.material));
    const stepsBefore = before.steps.map(withoutFiles);
    const steps = edited.steps.map((step, order) => withoutFiles({ ...step, order }));
    const kept = new Set(steps.map(step => step.id));
    const filesBefore = filesOf({ ...before, steps: before.steps.filter(step => kept.has(step.id)) });
    const files = filesOf(edited);

    return [
        ...catalogue.created.filter(material => linked.has(material.id)).map(creating('catalogue')),
        ...catalogue.shared.filter(material => linked.has(material.id))
            .map(material => updating('catalogue')({ id: material.id, activity: '' })),
        ...(original ? [] : [{ record: 'activity', kind: 'create', data: edited } satisfies ActivityWrite]),
        ...added(before.materials, edited.materials).map(creating('material')),
        ...changed(before.materials, edited.materials).map(updating('material')),
        ...added(before.workshops, edited.workshops).map(creating('workshop')),
        ...changed(before.workshops, edited.workshops).map(updating('workshop')),
        ...added(stepsBefore, steps).map(creating('step')),
        ...changed(stepsBefore, steps).map(updating('step')),
        ...added(filesBefore, files).map(creating('file')),
        ...changed(filesBefore, files).map(updating('file')),
        { record: 'activity', kind: 'update', id: edited.id, data: edited, ...(visual ? { visual } : {}) },
        ...dropped(before.steps, edited.steps).map(removing('step')),
        ...dropped(filesBefore, files).map(removing('file')),
        ...dropped(before.workshops, edited.workshops).map(removing('workshop')),
        ...dropped(before.materials, edited.materials).map(removing('material')),
    ];
}

/** Every file of the activity, each naming what holds it: a step, or none for a document. */
function filesOf(activity: ActivityData): ActivityFileData[] {
    const documents = activity.documents.map(file => ({ ...file, activity: activity.id, step: '' }));
    const resources = activity.steps.flatMap(step => step.resources.map(file => ({ ...file, activity: activity.id, step: step.id })));
    return [...documents, ...resources];
}

/** A step as it is written: its files point at it, and are written apart. */
function withoutFiles(step: ActivityStepData): ActivityStepData {
    return { ...step, resources: [] };
}

function creating<K extends RecordName>(record: K) {
    return (data: ActivityRecords[K]) => ({ record, kind: 'create', data }) as ActivityWrite;
}

function updating<K extends RecordName>(record: K) {
    return (data: Partial<ActivityRecords[K]> & BaseEntity) => ({ record, kind: 'update', id: data.id, data }) as ActivityWrite;
}

function removing<K extends RecordName>(record: K) {
    return (id: string) => ({ record, kind: 'remove', id }) as ActivityWrite;
}

/** What `after` holds that `before` did not. */
function added<T extends BaseEntity>(before: T[], after: T[]): T[] {
    const ids = new Set(before.map(item => item.id));
    return after.filter(item => !ids.has(item.id));
}

/**
 * What `after` changed of what `before` held. Compared as JSON: the edited record is a copy of the
 * one read, so its keys come in the same order — and a false positive costs a write, not a loss.
 */
function changed<T extends BaseEntity>(before: T[], after: T[]): T[] {
    const read = new Map(before.map(item => [item.id, JSON.stringify(item)]));
    return after.filter(item => read.has(item.id) && read.get(item.id) !== JSON.stringify(item));
}

/** The ids `before` held that `after` does not. */
function dropped<T extends BaseEntity>(before: T[], after: T[]): string[] {
    const ids = new Set(after.map(item => item.id));
    return before.filter(item => !ids.has(item.id)).map(item => item.id);
}

/** The list a record shows under on the form. */
const LIST_OF: Record<Exclude<RecordName, 'activity' | 'file'>, 'materials' | 'steps' | 'workshops'> = {
    catalogue: 'materials',
    material: 'materials',
    step: 'steps',
    workshop: 'workshops',
};

/** The list a write's record shows under. A file shows under its step, or the documents when it names none. */
function listOf(write: Exclude<ActivityWrite, { record: 'activity' }>): string {
    if (write.record !== 'file') return LIST_OF[write.record];
    return write.kind !== 'remove' && !write.data.step ? 'documents' : 'steps';
}

/**
 * Where a refused save shows its errors. The activity's own go to its fields. Any other record's
 * go under the list holding it, with the first of its codes: the form has no field for a step's
 * title, but it can say which list to look in.
 *
 * @param write the write the backend refused — undefined when it named none
 * @param fields that write's own field errors
 */
export function saveErrors(write: ActivityWrite | undefined, fields: FieldErrors): FieldErrors {
    if (!write || write.record === 'activity') return fields;

    const [first] = Object.values(fields);
    return { [listOf(write)]: first ?? {} };
}
