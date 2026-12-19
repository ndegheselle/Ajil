import { useAlert } from '@chapelure/ui/alerts/useAlert';
import { saveApi } from '@features/activities-authoring/api/save.api';
import {
    createPickedFile,
    filesWithinLimit,
    MAX_STEP_RESOURCES,
} from '@features/activities-authoring/models/step.edit';
import type { ActivityFileData } from '@features/activities/models/file';
import { type Ref } from 'vue';
import { useI18n } from 'vue-i18n';

/**
 * The files a step, or the activity, carries. A picked file stays in the browser, as a record
 * carrying it, and goes up with the activity's save — in the same batch as its step, so a file
 * never points at a step that was not stored. The save names its owner, from the list holding it.
 *
 * @param selected the step's files, or the activity's documents, as the input binds them
 */
export function usePickedFiles(selected: Ref<ActivityFileData[]>) {
    const { t } = useI18n();
    const alert = useAlert();

    function add(picked: File[]) {
        const { accepted, rejected } = filesWithinLimit(selected.value, picked);

        if (rejected)
            alert.error(t('inputs.file.upload.exceedNumber', { number: MAX_STEP_RESOURCES }));

        const files = accepted.map(file => createPickedFile(saveApi.newId(), file, URL.createObjectURL(file)));
        selected.value = [...selected.value, ...files];
    }

    /** Take a file off. The save deletes its record. */
    function remove(index: number) {
        selected.value = selected.value.filter((_, i) => i !== index);
    }

    return { add, remove };
}
