import type { ActivitiesStepsResponse, FileNameString, StepsResourcesResponse } from "@/backend/schema.g";
import { toEntities, toIds, type EntityMapper } from "@chapelure/core";
import { activityMaterialMapper, type ActivityMaterialPayload } from "@features/activities/api/material.mapper";
import { tipMapper, type ActivityTipPayload } from "@features/activities/api/tip.mapper";
import { workshopMapper, type ActivityWorkshopPayload } from "@features/activities/api/workshop.mapper";
import { byName } from "@features/activities/models/activity";
import type { ActivityResourceData, ActivityStepData } from "@features/activities/models/step";

/**
 * A resource as the backend stores it. `file` is the stored file's name coming back and the
 * upload itself going up — the asymmetry the entity's `url` exists to hide.
 */
export type ActivityResourcePayload = Omit<StepsResourcesResponse, 'file'> & { file?: string | File };

export const resourceMapper: EntityMapper<ActivityResourcePayload, ActivityResourceData> = {
    relations: [],
    toEntity: ({ expand: _expand, file, ...resource }, files) => ({
        ...resource,
        url: typeof file === 'string' && file ? files.getUrl(resource, file) : '',
    }),
    toPayload: ({ url: _url, ...resource }) => resource,
};

/**
 * A step as the backend stores it, with what an expanded read carries alongside. `visual` is the
 * stored file's name coming back, and the upload going up, as a resource's `file` is.
 */
export type ActivityStepPayload = Omit<ActivitiesStepsResponse<unknown, {
    materials?: ActivityMaterialPayload[];
    steps_resources_via_step?: ActivityResourcePayload[];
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

/** Reads and writes a step. Its resources point at it: it reads them, and never writes them. */
export const stepMapper: EntityMapper<ActivityStepPayload, ActivityStepData> = {
    relations: [
        "materials",
        ...activityMaterialMapper.relations.map(relation => `materials.${relation}`),
        "steps_resources_via_step",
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
        resources: byName(toEntities(expand?.steps_resources_via_step, resourceMapper, files)),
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
