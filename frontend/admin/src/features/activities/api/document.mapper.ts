import type { ActivitiesDocumentsResponse } from "@/backend/schema.g";
import type { EntityMapper } from "@chapelure/core";
import type { ActivityDocumentData } from "@features/activities/models/activity";

/**
 * A document as the backend stores it. `file` is the stored file's name coming back and the
 * upload itself going up, as a step resource's is.
 */
export type ActivityDocumentPayload = Omit<ActivitiesDocumentsResponse, 'file'> & { file?: string | File };

export const documentMapper: EntityMapper<ActivityDocumentPayload, ActivityDocumentData> = {
    relations: [],
    toEntity: ({ expand: _expand, file, ...document }, files) => ({
        ...document,
        url: typeof file === 'string' && file ? files.getUrl(document, file) : '',
    }),
    toPayload: ({ url: _url, ...document }) => document,
};
