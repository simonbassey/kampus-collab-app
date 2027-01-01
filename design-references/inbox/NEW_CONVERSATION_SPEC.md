# Inbox: New Conversation

## Verified backend contracts

Inspected the configured API's OpenAPI document at
<https://kampus-collab-btbxgab6b4fddje7.westeurope-01.azurewebsites.net/swagger/v1/swagger.json>
and compared it with the existing Flutter client.

| Operation | Contract | Existing client support |
| --- | --- | --- |
| List the authenticated user's follows | `GET /api/profile/me/following` returns `StudentProfileResponseDtoListApiResponse`. Each `StudentProfileResponseDto` includes `userId` and `profilePhotoUrl`, but the schema does not include a name or username. | Not implemented. `GET /api/users/{userId}/following` is declared in `ApiConstants`, but its OpenAPI response has no schema. |
| Load a followed user's display profile | `GET /api/profile/{userId}` is declared, but Swagger does not describe its response body. | `StudentProfileService.getUserProfileById` already parses the response as `StudentProfileModel`, including `fullName` and `username`. Use only through this existing client contract; the server schema remains undocumented. |
| List existing conversations | `GET /api/chats?page={page}&pageSize={pageSize}` returns a paged list of conversations and participant IDs/names. | Implemented by `MessagingApiService.conversations` and `MessagingController.loadConversations`. |
| Create a conversation | `POST /api/chats` accepts `CreateChatRequest`: required `participantIds` (one or more UUIDs), optional nullable `title`. | Not implemented. Swagger documents a `200` response without a response body schema. The client must not assume a returned conversation ID; after success it must refresh the conversation list and locate the new direct conversation. |
| Open a conversation | `GET /api/chats/{chatId}/messages` loads history; related read-state and live-update endpoints are already integrated. | Implemented by `MessagingController.openChat` and the existing conversation route. |

## Contract gaps and implementation constraints

- The followed-list DTO contains IDs and profile-photo URLs, but no searchable human-readable name. The existing public-profile client can enrich those rows with `fullName`/`username`; the backend's OpenAPI schema for that profile response is missing. Keep a stable ID fallback visible/searchable if enrichment returns no name.
- The `POST /api/chats` request shape is documented, but its response body and participant semantics (whether the authenticated user must also appear in `participantIds`) are not. The client must not parse an invented create response. A successful create is followed by a fresh paginated conversation-list lookup; surface an explicit error if the created direct conversation cannot be found.
- Existing conversations are found by scanning the paginated `GET /api/chats` results for a direct conversation containing the selected user and authenticated user. Do not create a duplicate if the list cannot be loaded completely.
- These findings come from the published OpenAPI document and current client code. They do not guarantee that the configured server deployment implements the published schema without drift.

## New Conversation flow

Inbox → New Conversation → load followed users → search/filter → select a user → open the existing direct conversation or submit the documented create request → refresh the conversation list → navigate to the existing conversation screen.

## Implementation status

The Inbox action, followed-user list/search, and selection flow are implemented. Names and usernames are enriched through the existing public-profile client; if that request has no usable name, the UI displays and searches the followed user's ID with a visible notice.

Selection scans the paginated conversation list before creating anything. If no direct conversation exists, the client submits the selected user's ID in `participantIds`, then scans the refreshed list to obtain the conversation ID. It does not infer an ID from the undocumented create response. If the create succeeds but the new conversation cannot be resolved, the UI reports the issue and suppresses a duplicate create attempt for that user during the current controller lifetime.

The OpenAPI document does not state whether the authenticated user should be included in `participantIds`; the client currently sends only the selected followed user and relies on the authenticated request context. Confirm this server behavior, the create response, and the public-profile response schema with the backend team.
