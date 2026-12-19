import type { ActivitiesFilesResponse } from "@/backend/schema.g";
import type { Entity } from "@chapelure/core";

/**
 * A file of an activity: a step's resource when it names the step, the activity's own document to
 * print when it names none. A picked file stays in the browser until the activity's save uploads
 * it — see `file.mapper.ts` for the two sides of `file`.
 */
export type ActivityFileData = Entity<Omit<ActivitiesFilesResponse, 'file'>, {
    /** Where the stored file can be read; a picked file's preview until the save stores it. */
    url: string;
    /** The picked file, on its way up. Set on a create and never after. */
    file?: File;
}>;

/** What a file shows as its picture: its own url when it is an image, empty otherwise (a PDF). */
export function pictureOf(file: ActivityFileData): string {
    return /\.(png|jpe?g|gif|webp)(\?|$)/i.test(file.url) ? file.url : '';
}
