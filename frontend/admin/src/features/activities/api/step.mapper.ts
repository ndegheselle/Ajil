import type { ActivitiesStepsResponse, FileNameString } from "@/backend/schema.g";
import { toEntities, toIds, type EntityMapper } from "@chapelure/core";
import { fileMapper, type ActivityFilePayload } from "@features/activities/api/file.mapper";
import { activityMaterialMapper, type ActivityMaterialPayload } from "@features/activities/api/material.mapper";
import { tipMapper, type ActivityTipPayload } from "@features/activities/api/tip.mapper";
import { workshopMapper, type ActivityWorkshopPayload } from "@features/activities/api/workshop.mapper";
import { byName } from "@features/activities/models/activity";
import type { ActivityStepData } from "@features/activities/models/step";

/**
 * A step as the backend stores it, with what an expanded read carries alongside. `visual` is the
 * stored file's name coming back, and the upload going up, as a file's `file` is.
 */
export type ActivityStepPayload = Omit<ActivitiesStepsResponse<unknown, {
    materials?: ActivityMaterialPayload[];
    activities_files_via_step?: ActivityFilePayload[];
    tips?: ActivityTipPayload[];
    workshops?: ActivityWorkshopPayload[];
}>, 'visual'> & { visual?: string | File };

/**
 * A step's actions as they are kept: `actions` is a JSON column, so it may hold anything, or
 * nothing on a step written before it existed. Only text is an action, trimmed, and a blank one
 * is none — the editor leaves its emptied rows to this.
 */
function actionsOf(value: unknown): string[] {
    if (!Array.isArray(value)) return [];
    return value
        .filter((action): action is string => typeof action === 'string')
        .map(action => action.trim())
        .filter(action => action !== '');
}

/** Reads and writes a step. Its files point at it: it reads them, and never writes them. */
export const stepMapper: EntityMapper<ActivityStepPayload, ActivityStepData> = {
    relations: [
        "materials",
        ...activityMaterialMapper.relations.map(relation => `materials.${relation}`),
        "activities_files_via_step",
        "tips",
        // Shallow: a step only names its stations. Their material is read with the activity's own.
        "workshops",
    ],
    toEntity: ({ expand, visual, actions, ...step }, files) => ({
        ...step,
        actions: actionsOf(actions),
        visual: (typeof visual === 'string' ? visual : '') as FileNameString,
        visualUrl: typeof visual === 'string' && visual ? files.getUrl(step, visual) : '',
        materials: toEntities(expand?.materials, activityMaterialMapper, files),
        resources: byName(toEntities(expand?.activities_files_via_step, fileMapper, files)),
        tips: toEntities(expand?.tips, tipMapper, files),
        workshops: toEntities(expand?.workshops, workshopMapper, files),
    }),
    // A stored picture is left as it is: only a new one, or none, is written.
    toPayload: ({ actions, materials, resources: _resources, tips, workshops, visual, visualUrl: _url, visualFile, ...step }) => ({
        ...step,
        ...(actions && { actions: actionsOf(actions) }),
        ...(visualFile ? { visual: visualFile } : visual === '' ? { visual: '' } : {}),
        ...(materials && { materials: toIds(materials) }),
        ...(tips && { tips: toIds(tips) }),
        ...(workshops && { workshops: toIds(workshops) }),
    }),
};
