import type { ActivitiesMaterialsResponse, CatalogMaterialsResponse } from "@/backend/schema.g";
import { emptyIfNull, omit, type EntityMapper } from "@chapelure/core";
import type { ActivityMaterialData, MaterialData } from "@features/activities/models/material";

/** A catalogue material as the backend stores it. */
export type MaterialPayload = CatalogMaterialsResponse;

/**
 * Reads no category or management mode, the empty string the backend stores, as `null`, and
 * writes it back so. An update carrying neither leaves the stored ones alone: renaming does not
 * empty them.
 */
export const materialMapper: EntityMapper<MaterialPayload, MaterialData> = {
    relations: [],
    toEntity: ({ expand: _, ...material }) => ({
        ...material,
        category: material.category || null,
        management: material.management || null,
    }),
    toPayload: ({ category, management, ...material }) => ({
        ...material,
        ...(category !== undefined && { category: emptyIfNull(category) }),
        ...(management !== undefined && { management: emptyIfNull(management) }),
    }),
};

/** An activity's link to a catalogue material, with the material an expanded read carries. */
export type ActivityMaterialPayload = ActivitiesMaterialsResponse<{
    material?: MaterialPayload;
}>;

/**
 * Reads the link with the catalogue material's name folded in, so a list of what an activity
 * needs is one list. The name never goes back: a link writes its ids and its quantity.
 */
export const activityMaterialMapper: EntityMapper<ActivityMaterialPayload, ActivityMaterialData> = {
    relations: ["material"],
    toEntity: ({ expand, ...link }) => ({ ...link, name: expand?.material?.name ?? "" }),
    toPayload: (link) => omit(link, "name"),
};
