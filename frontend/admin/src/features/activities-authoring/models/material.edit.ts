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
 * Matched anywhere in the name, whatever its case and accents. Another activity's own material is offered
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
 * has it, nor when the activity lists it, whatever its case and accents.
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

/** The catalogue material going by a name, whatever its case and accents. */
export function materialNamed(catalogue: MaterialData[], name: string): MaterialData | undefined {
    const wanted = nameKey(name);
    return catalogue.find(material => nameKey(material.name) === wanted);
}

/**
 * Comparison key for a name: two spellings of the same name share one. Case, accents,
 * ligatures and repeated spaces do not tell two names apart.
 */
export function nameKey(name: string | undefined): string {
    return (name ?? "")
        .toLowerCase()
        .replace(/œ/g, "oe")
        .replace(/æ/g, "ae")
        .normalize("NFD")
        .replace(/\p{Diacritic}/gu, "")
        .replace(/\s+/g, " ")
        .trim();
}

// ── Near duplicates ─────────────────────────────────────────────────────────────────────────

/** The existing materials a new name is close to: the ones to pick, and the ones already listed. */
export interface SimilarMaterials {
    offered: MaterialData[];
    listed: string[];
}

/**
 * What to suggest instead of creating the typed name: a plural or a typo of an existing one.
 * Another activity's own material is included, since creating a near copy of it is the
 * duplicate to avoid. Nothing for a name that cannot be created.
 */
export function similarMaterials(
    search: string,
    catalogue: MaterialData[],
    selected: ActivityMaterialData[],
): SimilarMaterials {
    if (!canCreateMaterial(search, catalogue, selected)) return { offered: [], listed: [] };

    const taken = new Set(selected.map(link => link.material));
    const offered = catalogue
        .filter(material => !taken.has(material.id) && isCloseName(search, material.name))
        .sort((a, b) => a.name.localeCompare(b.name));
    const listed = selected.map(link => link.name).filter(name => isCloseName(search, name));

    return { offered, listed };
}

/**
 * Whether two names are a few typing mistakes apart. The shorter the name, the fewer are
 * allowed: under four letters, one changed letter makes another word.
 */
export function isCloseName(typed: string, existing: string): boolean {
    const a = nameKey(typed);
    const b = nameKey(existing);
    const length = Math.min(a.length, b.length);
    const allowed = length < 4 ? 0 : length < 8 ? 1 : 2;

    return editDistance(a, b) <= allowed;
}

/**
 * How many letters to add, drop, change or swap with their neighbour to turn one word into the
 * other (optimal string alignment distance).
 */
function editDistance(a: string, b: string): number {
    let beforePrevious: number[] = [];
    let previous = Array.from({ length: b.length + 1 }, (_, j) => j);

    for (let i = 1; i <= a.length; i++) {
        const row = [i];
        for (let j = 1; j <= b.length; j++) {
            const change = a[i - 1] === b[j - 1] ? 0 : 1;
            let cost = Math.min(previous[j]! + 1, row[j - 1]! + 1, previous[j - 1]! + change);
            const swapped = i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1];
            if (swapped) cost = Math.min(cost, beforePrevious[j - 2]! + 1);
            row.push(cost);
        }
        beforePrevious = previous;
        previous = row;
    }

    return previous[b.length]!;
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
