import type { ActivityData } from "@features/activities/models/activity";
import type { ActivityMaterialData, MaterialData } from "@features/activities/models/material";

/**
 * The activity's material list seen from its author's side: which catalogue materials to offer,
 * when a typed name is a new one, and what removing one leaves behind.
 */

// ── The records ─────────────────────────────────────────────────────────────────────────────

/**
 * The activity's link to a catalogue material, the name folded in as a read would. Written with
 * the activity, so its id is chosen here for the activity to list it.
 */
export function createMaterialLink(
    id: string,
    activity: string,
    material: MaterialData,
    quantity: string = "",
): ActivityMaterialData {
    return { id, activity, material: material.id, name: material.name, quantity } as ActivityMaterialData;
}

/**
 * A name the catalogue does not have yet, created with the activity that first links it, and
 * offered to that activity only: a name typed for one activity is often of no use to the others.
 */
export function createCatalogueMaterial(id: string, name: string, activity: string): MaterialData {
    return { id, name: name.trim(), category: null, management: null, activity } as MaterialData;
}

/**
 * What an edit changes in the catalogue, for the save to write: the names it added, and the
 * other activities' own materials it picked, which two activities now use and so become common.
 */
export interface CatalogueEdits {
    created: MaterialData[];
    shared: MaterialData[];
}

export const NO_CATALOGUE_EDITS: CatalogueEdits = { created: [], shared: [] };

/** The catalogue edits once `material` is picked for the activity: shared, if it was another activity's own. */
export function editsAfterPicking(edits: CatalogueEdits, material: MaterialData, activity: string): CatalogueEdits {
    if (!isOtherActivitys(material, activity)) return edits;
    return { ...edits, shared: [...edits.shared, material] };
}

// ── Picking one ─────────────────────────────────────────────────────────────────────────────

/**
 * The catalogue materials to offer for the activity: the ones it does not list yet, narrowed by
 * what the user typed, by name.
 *
 * Matched case-insensitively, anywhere in the name. Another activity's own material is offered
 * only once its whole name is typed: the catalogue refuses the name a second time, so it is the
 * only way to use it.
 *
 * @param activity the activity being edited
 */
export function materialSuggestions(
    catalogue: MaterialData[],
    selected: ActivityMaterialData[],
    search: string = "",
    activity: string = "",
): MaterialData[] {
    const taken = new Set(selected.map(link => link.material));
    const term = nameKey(search);
    const offered = (material: MaterialData) =>
        !isOtherActivitys(material, activity) || nameKey(material.name) === term;

    return catalogue
        .filter(material => !taken.has(material.id) && nameKey(material.name).includes(term) && offered(material))
        .sort((a, b) => a.name.localeCompare(b.name));
}

/** Whether the material is another activity's own, rather than common or this activity's. */
export function isOtherActivitys(material: MaterialData, activity: string): boolean {
    return !!material.activity && material.activity !== activity;
}

/**
 * Whether what the user typed is worth adding to the catalogue — not when the catalogue already
 * has it, whatever its case, and not when the activity lists it: the backend would refuse the one,
 * and the other is already there.
 */
export function canCreateMaterial(
    search: string,
    catalogue: MaterialData[],
    selected: ActivityMaterialData[],
): boolean {
    const name = nameKey(search);
    if (!name) return false;

    return !materialNamed(catalogue, name) && !selected.some(link => nameKey(link.name) === name);
}

/** The catalogue material going by a name, whatever its case — the one the backend would refuse to repeat. */
export function materialNamed(catalogue: MaterialData[], name: string): MaterialData | undefined {
    const wanted = nameKey(name);
    return catalogue.find(material => nameKey(material.name) === wanted);
}

/** Comparison key for a name: two spellings of the same name share one. */
export function nameKey(name: string | undefined): string {
    return (name ?? "").trim().toLowerCase();
}

// ── Removing one ────────────────────────────────────────────────────────────────────────────

/**
 * The activity once a material is taken off it: off its list, and off every step and workshop
 * that recalled it. The backend drops those links itself when the link is deleted; this is the
 * screen catching up, so a step still holding the id does not send it back on its next save.
 */
export function withoutMaterial(activity: ActivityData, id: string): ActivityData {
    const kept = (materials: ActivityMaterialData[]) => materials.filter(material => material.id !== id);

    return {
        ...activity,
        materials: kept(activity.materials),
        steps: activity.steps.map(step => ({ ...step, materials: kept(step.materials) })),
        workshops: activity.workshops.map(workshop => ({ ...workshop, materials: kept(workshop.materials) })),
    };
}
