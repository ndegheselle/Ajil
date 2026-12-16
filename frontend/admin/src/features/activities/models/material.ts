import { CatalogMaterialsCategoryOptions, CatalogMaterialsManagementOptions, type ActivitiesMaterialsResponse, type CatalogMaterialsResponse } from "@/backend/schema.g";
import type { Entity } from "@chapelure/core";

/** What sorts the catalogue: a fixed list, changed by a backend migration. */
export const MaterialCategory = CatalogMaterialsCategoryOptions;
export type MaterialCategory = CatalogMaterialsCategoryOptions;

/** The categories, in the order the screens offer them. */
export const MATERIAL_CATEGORIES = Object.values(MaterialCategory);

/**
 * What becomes of a material once the activity is over: used up, kept, gathered for recycling,
 * or given back. Independent of its category.
 */
export const MaterialManagement = CatalogMaterialsManagementOptions;
export type MaterialManagement = CatalogMaterialsManagementOptions;

/** The management modes, in the order the screens offer them. */
export const MATERIAL_MANAGEMENTS = Object.values(MaterialManagement);

/**
 * A material of the catalogue every activity picks from. A name, a category and a management
 * mode, and nothing an activity decides: how much of it one needs is on the activity's own link
 * to it. `activity` is the one activity it is offered to, or empty when it is common to all.
 */
export type MaterialData = Entity<CatalogMaterialsResponse, {
    /** `null` when it has none. */
    category: MaterialCategory | null;
    /** `null` when it has none. */
    management: MaterialManagement | null;
}>;

/**
 * Something the activity needs, with how much of it: the activity's link to a catalogue
 * material. `material` is the catalogue row's id and `name` its name, carried along so a list
 * of them reads as one. The activity's steps and workshops recall these links, not the catalogue.
 */
export type ActivityMaterialData = Entity<ActivitiesMaterialsResponse, {
    /** The catalogue material's name. Read only: renaming is the catalogue's business. */
    name: string;
}>;
