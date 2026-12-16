import { useAlert } from '@chapelure/ui/alerts/useAlert';
import { saveApi } from '@features/activities-authoring/api/save.api';
import {
    createPickedFile,
    filesWithinLimit,
    MAX_STEP_RESOURCES,
    type FileOwner,
    type PickedFile,
} from '@features/activities-authoring/models/step.edit';
import { type Ref } from 'vue';
import { useI18n } from 'vue-i18n';

/**
 * The files a step, or the activity, carries. A picked file stays in the browser, as a record
 * carrying it, and goes up with the activity's save — in the same batch as its owner, so an owner
 * never points at a file that was not stored, nor a file at an owner that was not.
 *
 * `owner` is a getter: the step modal shows one step after another without being rebuilt, so the
 * owner has to be read on each pick rather than captured.
 *
 * @param selected the owner's files, as the input binds them
 */
export function usePickedFiles<T extends PickedFile>(selected: Ref<T[]>, owner: () => FileOwner) {
    const { t } = useI18n();
    const alert = useAlert();

    function add(picked: File[]) {
        const { accepted, rejected } = filesWithinLimit(selected.value, picked);

        if (rejected)
            alert.error(t('inputs.file.upload.exceedNumber', { number: MAX_STEP_RESOURCES }));

        const files = accepted.map(file => createPickedFile<T>(saveApi.newId(), owner(), file, URL.createObjectURL(file)));
        selected.value = [...selected.value, ...files];
    }

    /**
     * Unlink a file. Its record is deleted by the save — the activity's documents — or by
     * `backend/api/hooks` — a step's resources, since `activities_steps.resources` cascades and
     * deleting one would take the step too.
     */
    function remove(index: number) {
        selected.value = selected.value.filter((_, i) => i !== index);
    }

    return { add, remove };
}
