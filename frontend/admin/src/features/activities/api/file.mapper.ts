import type { ActivitiesFilesResponse } from "@/backend/schema.g";
import type { EntityMapper } from "@chapelure/core";
import type { ActivityFileData } from "@features/activities/models/file";

/**
 * A file as the backend stores it. `file` is the stored file's name coming back and the upload
 * itself going up — the asymmetry the entity's `url` exists to hide.
 */
export type ActivityFilePayload = Omit<ActivitiesFilesResponse, 'file'> & { file?: string | File };

export const fileMapper: EntityMapper<ActivityFilePayload, ActivityFileData> = {
    relations: [],
    toEntity: ({ expand: _expand, file, ...stored }, files) => ({
        ...stored,
        url: typeof file === 'string' && file ? files.getUrl(stored, file) : '',
    }),
    toPayload: ({ url: _url, ...stored }) => stored,
};
