import type { FieldErrors } from "@chapelure/core";
import type { ActivityMaterialData } from "@features/activities/models/material";
import type { ActivityData } from "@features/activities/models/activity";
import type { ActivityWorkshopData } from "@features/activities/models/workshop";

/**
 * A blank workshop, for the modal to fill in. Like a step's, its id is chosen here so the activity
 * can list it in the save that creates it. `name` is required by the collection, hence the
 * placeholder.
 */
export function createEmptyWorkshop(id: string, activity: string, name: string): ActivityWorkshopData {
    return {
        id,
        activity,
        name,
        theme: "",
        challenges: "",
        adults_required: 0,
        materials: [] as ActivityMaterialData[],
    } as ActivityWorkshopData;
}

/**
 * What the collection would refuse in a workshop, keyed as its errors are. Checked as the modal
 * closes: a refusal at save time would point at the whole save rather than at the field.
 */
export function workshopProblems(workshop: Pick<ActivityWorkshopData, 'name'>): FieldErrors {
    return workshop.name?.trim() ? {} : { name: { code: 'validation_required' } };
}

/**
 * The activity once a station is taken off it: off its list, and off every step naming it. The
 * backend drops it from the steps itself when it is deleted; a station never saved has no record
 * to delete, so a step still naming it would make the save refuse.
 */
export function withoutWorkshop(activity: ActivityData, id: string): ActivityData {
    return {
        ...activity,
        workshops: activity.workshops.filter(workshop => workshop.id !== id),
        steps: activity.steps.map(step => ({ ...step, workshops: step.workshops.filter(workshop => workshop.id !== id) })),
    };
}
