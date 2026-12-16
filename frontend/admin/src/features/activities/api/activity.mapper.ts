import type { ActivitiesResponse } from "@/backend/schema.g";
import { emptyIfNull, toEntities, toIds, type EntityMapper } from "@chapelure/core";
import { documentMapper, type ActivityDocumentPayload } from "@features/activities/api/document.mapper";
import { activityMaterialMapper, type ActivityMaterialPayload } from "@features/activities/api/material.mapper";
import { safetyInstructionMapper, type SafetyInstructionPayload } from "@features/activities/api/safety.mapper";
import { stepMapper, type ActivityStepPayload } from "@features/activities/api/step.mapper";
import { tagMapper, type ActivityTagPayload } from "@features/activities/api/tag.mapper";
import { workshopMapper, type ActivityWorkshopPayload } from "@features/activities/api/workshop.mapper";
import { DEVELOPMENT_AXES, type ActivityData, type DevelopmentAxis } from "@features/activities/models/activity";
import type { ActivityTagData } from "@features/activities/models/tag";

/** An activity as the backend stores it, with what an expanded read carries alongside. */
export type ActivityPayload = ActivitiesResponse<{
    steps?: ActivityStepPayload[];
    materials?: ActivityMaterialPayload[];
    workshops?: ActivityWorkshopPayload[];
    documents?: ActivityDocumentPayload[];
    theme_tags?: ActivityTagPayload[];
    imaginary_tags?: ActivityTagPayload[];
    goal_tags?: ActivityTagPayload[];
    ideal_for_tags?: ActivityTagPayload[];
    development_tags?: ActivityTagPayload[];
    safety_instructions?: SafetyInstructionPayload[];
}>;

/** The tag relations, one per place a tag goes in the families. */
const TAG_RELATIONS = [
    'theme_tags', 'imaginary_tags', 'goal_tags', 'ideal_for_tags', 'development_tags',
] as const;
type TagRelation = typeof TAG_RELATIONS[number];

/**
 * The columns stay flat and the entity groups them by family (ADR 0015), so this is where the
 * two meet: each family is read out of its columns, and written back into them.
 */
export const activityMapper: EntityMapper<ActivityPayload, ActivityData> = {
    relations: [
        "steps",
        ...stepMapper.relations.map(relation => `steps.${relation}`),
        "materials",
        ...activityMaterialMapper.relations.map(relation => `materials.${relation}`),
        "workshops",
        ...workshopMapper.relations.map(relation => `workshops.${relation}`),
        "documents",
        ...TAG_RELATIONS,
        "safety_instructions",
    ],
    toEntity: (activity, files) => {
        const { expand } = activity;
        const tags = (relation: TagRelation) => toEntities(expand?.[relation], tagMapper, files);
        const developmentTags = tags('development_tags');
        const development = Object.fromEntries(
            DEVELOPMENT_AXES.map(axis => [axis, developmentTags.filter(tag => tag.type === axis)]),
        );

        return {
            id: activity.id,
            created: activity.created,
            updated: activity.updated,
            collectionId: activity.collectionId,
            collectionName: activity.collectionName,
            name: activity.name,
            summary: activity.summary ?? "",
            description: activity.description,
            state: activity.state,
            user: activity.user,
            visual: activity.visual,
            visualUrl: activity.visual ? files.getUrl(activity, activity.visual) : "",
            visualBrief: activity.visual_brief,
            sourceId: activity.source_id ?? "",
            gatherDuration: activity.gather_duration ?? 0,

            classification: {
                format: activity.format || null,
                practices: activity.practices ?? [],
                themes: tags('theme_tags'),
            },
            imaginary: {
                rule: activity.imaginary_rule || null,
                universes: tags('imaginary_tags'),
            },
            audience: {
                ageMin: activity.age_min,
                ageMax: activity.age_max,
                participantsMin: activity.participants_min,
                participantsMax: activity.participants_max,
                childrenPace: activity.children_pace || null,
                ageVariants: activity.age_variants,
            },
            supervision: {
                hostEffort: activity.host_effort || null,
                hostsRequired: activity.recommended_hosts_numbers,
                crossSupervision: activity.cross_supervision,
                notes: activity.supervision_notes,
            },
            place: {
                indoor: activity.indoor,
                outdoor: activity.outdoor,
                locations: activity.locations ?? [],
                conditions: activity.conditions,
                seasons: activity.seasons ?? [],
            },
            safety: {
                instructions: toEntities(expand?.safety_instructions, safetyInstructionMapper, files),
            },
            pedagogy: {
                goals: tags('goal_tags'),
                idealFor: tags('ideal_for_tags'),
                development: development as Record<DevelopmentAxis, ActivityTagData[]>,
            },

            steps: toEntities(expand?.steps, stepMapper, files),
            materials: toEntities(expand?.materials, activityMaterialMapper, files),
            workshops: toEntities(expand?.workshops, workshopMapper, files),
            documents: toEntities(expand?.documents, documentMapper, files),
        };
    },
    toPayload: (activity) => {
        const {
            visualUrl: _url, visualBrief, sourceId, gatherDuration,
            classification, imaginary, audience, supervision, place, safety, pedagogy,
            steps, materials, workshops, documents,
            ...columns
        } = activity;

        return {
            ...columns,
            ...(visualBrief !== undefined && { visual_brief: visualBrief }),
            ...(sourceId !== undefined && { source_id: sourceId }),
            ...(gatherDuration !== undefined && { gather_duration: gatherDuration }),
            ...(classification && {
                format: emptyIfNull(classification.format),
                practices: classification.practices,
                theme_tags: toIds(classification.themes),
            }),
            ...(imaginary && {
                imaginary_rule: emptyIfNull(imaginary.rule),
                imaginary_tags: toIds(imaginary.universes),
            }),
            ...(audience && {
                age_min: audience.ageMin,
                age_max: audience.ageMax,
                participants_min: audience.participantsMin,
                participants_max: audience.participantsMax,
                children_pace: emptyIfNull(audience.childrenPace),
                age_variants: audience.ageVariants,
            }),
            ...(supervision && {
                host_effort: emptyIfNull(supervision.hostEffort),
                recommended_hosts_numbers: supervision.hostsRequired,
                cross_supervision: supervision.crossSupervision,
                supervision_notes: supervision.notes,
            }),
            ...(place && {
                indoor: place.indoor,
                outdoor: place.outdoor,
                locations: place.locations,
                conditions: place.conditions,
                seasons: place.seasons,
            }),
            ...(safety && { safety_instructions: toIds(safety.instructions) }),
            ...(pedagogy && {
                goal_tags: toIds(pedagogy.goals),
                ideal_for_tags: toIds(pedagogy.idealFor),
                development_tags: toIds(Object.values(pedagogy.development).flat()),
            }),
            ...(steps && { steps: toIds(steps) }),
            ...(materials && { materials: toIds(materials) }),
            ...(workshops && { workshops: toIds(workshops) }),
            ...(documents && { documents: toIds(documents) }),
        };
    },
};
