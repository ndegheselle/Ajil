/**
 * The only file in the app that knows which backend it talks to. `@chapelure/pocketbase` may
 * not be imported anywhere else in frontend/admin/src — everything downstream uses the ports built here.
 */
import { Collections } from '@/backend/schema.g';
import type { BaseEntity, BatchFactory, CrudFactory, EntityMapper, IAuthProvider, IdFactory } from '@chapelure/core';
import {
    createPocketBaseAuth,
    createPocketBaseBatch,
    createPocketBaseCrud,
    initPocketBase,
    pocketBaseId,
} from '@chapelure/pocketbase';

declare global {
    interface Window {
        /**
         * Set by /config.js, which the image writes when it starts: the API to call, and the version
         * deployed with its commit, empty outside a deploy. Absent on the dev server.
         */
        runtimeConfig?: { apiUrl?: string; version?: string; commit?: string };
    }
}

// The image's config.js first, so one build runs on every environment; VITE_API_URL is the dev
// server's and the tests'.
const apiUrl = window.runtimeConfig?.apiUrl ?? import.meta.env.VITE_API_URL;
if (!apiUrl)
    throw new Error('VITE_API_URL is not set — copy frontend/admin/.env.example to frontend/admin/.env.');

const client = initPocketBase(apiUrl);

/** A CRUD service for one collection, reading through to the server every time. */
export const crud: CrudFactory = <TPayload extends BaseEntity, TEntity extends BaseEntity>(
    collection: string,
    mapper: EntityMapper<TPayload, TEntity>,
) => createPocketBaseCrud<TPayload, TEntity>(client, collection, mapper);

/** Writes over several collections, sent as one transaction. A fresh batch on every call. */
export const batch: BatchFactory = () => createPocketBaseBatch(client);

/** An id for a record that a batch creates, so the rest of the batch can point at it. */
export const newId: IdFactory = pocketBaseId;

/**
 * A call to one of the backend's own routes, as the signed-in user. A JSON answer comes back
 * parsed; an error status throws.
 */
export function send<T>(path: string, init: { method: string; body?: FormData }): Promise<T> {
    return client.send<T>(path, init);
}

/**
 * The auth provider, narrowed to the caller's user type. The session holds `fields` of the user
 * and nothing more. Every provider shares the client's one session.
 */
export function authProvider<TUser extends BaseEntity>(fields: (keyof TUser & string)[]): IAuthProvider<TUser> {
    return createPocketBaseAuth<TUser>(client, Collections.Users, fields);
}
