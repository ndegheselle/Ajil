import { crud } from "@/backend";
import { Collections, type ActivitiesResponse } from "@/backend/schema.g";
import type { EntityMapper } from "@chapelure/core";
import { materialMapper } from "@features/activities/api/material.mapper";
import type { ActivityChoice } from "@features/catalogue-authoring/models/catalogue.edit";

// The catalogue every activity picks its materials from. The backend refuses a name it already
// has, whatever its case. Deleting a material cascades to the activities' links to it: it leaves
// every activity that listed it, and every step and workshop that recalled it.
export const materialsApi = crud(Collections.CatalogMaterials, materialMapper);

/** An activity read for its name only, expanding nothing: what a material may be given to. */
const activityChoiceMapper: EntityMapper<ActivitiesResponse, ActivityChoice> = {
    relations: [],
    toEntity: ({ id, name }) => ({ id, name }),
    toPayload: () => { throw new Error('the catalogue never writes an activity'); },
};

/** The activities a material can be given to. */
export const activityChoicesApi = crud(Collections.Activities, activityChoiceMapper);
