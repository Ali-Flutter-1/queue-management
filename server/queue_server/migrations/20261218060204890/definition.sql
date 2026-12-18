BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- Class AdminAuditEvent as table admin_audit_event
--
CREATE TABLE "admin_audit_event" (
    "id" bigserial PRIMARY KEY,
    "actorUserId" bigint NOT NULL,
    "businessId" bigint NOT NULL,
    "action" text NOT NULL,
    "fromValue" text,
    "toValue" text,
    "at" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "admin_audit_business_idx" ON "admin_audit_event" USING btree ("businessId", "at");

--
-- Class AppUser as table app_user
--
CREATE TABLE "app_user" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "phone" text NOT NULL,
    "name" text,
    "isPlatformAdmin" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL,
    "signedInAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "app_user_auth_idx" ON "app_user" USING btree ("authUserId");
CREATE UNIQUE INDEX "app_user_phone_idx" ON "app_user" USING btree ("phone");

--
-- Class Bed as table bed
--
CREATE TABLE "bed" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "wardId" bigint NOT NULL,
    "label" text NOT NULL,
    "status" text NOT NULL,
    "reservedForTicketId" bigint
);

-- Indexes
CREATE INDEX "bed_ward_idx" ON "bed" USING btree ("wardId");

--
-- Class BedAllocation as table bed_allocation
--
CREATE TABLE "bed_allocation" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "bedId" bigint NOT NULL,
    "ticketId" bigint NOT NULL,
    "startedAt" timestamp without time zone NOT NULL,
    "endedAt" timestamp without time zone,
    "assignedBy" bigint NOT NULL
);

-- Indexes
CREATE INDEX "bed_allocation_bed_idx" ON "bed_allocation" USING btree ("bedId");
CREATE INDEX "bed_allocation_ticket_idx" ON "bed_allocation" USING btree ("ticketId");

--
-- Class BedWaitlistEntry as table bed_waitlist_entry
--
CREATE TABLE "bed_waitlist_entry" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "wardId" bigint NOT NULL,
    "ticketId" bigint NOT NULL,
    "addedAt" timestamp without time zone NOT NULL,
    "status" text NOT NULL,
    "offeredBedId" bigint
);

-- Indexes
CREATE INDEX "bed_waitlist_ward_idx" ON "bed_waitlist_entry" USING btree ("wardId");

--
-- Class Branch as table branch
--
CREATE TABLE "branch" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "name" text NOT NULL,
    "address" text NOT NULL DEFAULT ''::text,
    "lat" double precision,
    "lng" double precision,
    "utcOffsetMinutes" bigint NOT NULL DEFAULT 300,
    "requireCheckIn" boolean NOT NULL DEFAULT false,
    "noShowMinutes" bigint NOT NULL DEFAULT 10,
    "customerChoosesStaff" boolean NOT NULL DEFAULT false,
    "assignmentMode" text NOT NULL DEFAULT 'manual'::text,
    "notifyChannel" text NOT NULL DEFAULT 'off'::text,
    "nearTurnAt" bigint NOT NULL DEFAULT 3,
    "scheduleJson" text,
    "displayToken" text
);

-- Indexes
CREATE INDEX "branch_business_idx" ON "branch" USING btree ("businessId");

--
-- Class Business as table business
--
CREATE TABLE "business" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "slug" text NOT NULL,
    "type" text NOT NULL,
    "status" text NOT NULL,
    "modules" json,
    "listedInDiscovery" boolean NOT NULL DEFAULT true,
    "ownerUserId" bigint,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "business_slug_idx" ON "business" USING btree ("slug");

--
-- Class Counter as table counter
--
CREATE TABLE "counter" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "branchId" bigint NOT NULL,
    "name" text NOT NULL,
    "status" text NOT NULL,
    "serviceIds" json NOT NULL,
    "kind" text NOT NULL DEFAULT 'desk'::text,
    "currentStaffId" bigint
);

-- Indexes
CREATE INDEX "counter_branch_idx" ON "counter" USING btree ("branchId");

--
-- Class IdempotencyRecord as table idempotency_record
--
CREATE TABLE "idempotency_record" (
    "id" bigserial PRIMARY KEY,
    "key" text NOT NULL,
    "userId" bigint,
    "operation" text NOT NULL,
    "resultId" bigint,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "idempotency_key_idx" ON "idempotency_record" USING btree ("key");

--
-- Class IssueReport as table issue_report
--
CREATE TABLE "issue_report" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "branchId" bigint NOT NULL,
    "ticketId" bigint NOT NULL,
    "tokenNo" bigint NOT NULL,
    "kind" text NOT NULL,
    "serviceName" text,
    "note" text,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "issue_report_ticket_idx" ON "issue_report" USING btree ("ticketId");
CREATE INDEX "issue_report_branch_idx" ON "issue_report" USING btree ("branchId", "createdAt");

--
-- Class Membership as table membership
--
CREATE TABLE "membership" (
    "id" bigserial PRIMARY KEY,
    "userId" bigint NOT NULL,
    "businessId" bigint NOT NULL,
    "role" text NOT NULL,
    "branchId" bigint,
    "canManageBeds" boolean NOT NULL DEFAULT false
);

-- Indexes
CREATE UNIQUE INDEX "membership_user_business_idx" ON "membership" USING btree ("userId", "businessId");

--
-- Class OtpChallenge as table otp_challenge
--
CREATE TABLE "otp_challenge" (
    "id" bigserial PRIMARY KEY,
    "phone" text NOT NULL,
    "codeHash" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "attempts" bigint NOT NULL DEFAULT 0,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "otp_phone_idx" ON "otp_challenge" USING btree ("phone");

--
-- Class OutboundMessage as table outbound_message
--
CREATE TABLE "outbound_message" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "branchId" bigint NOT NULL,
    "ticketId" bigint NOT NULL,
    "tokenNo" bigint NOT NULL,
    "channel" text NOT NULL,
    "type" text NOT NULL,
    "to" text,
    "peopleAhead" bigint,
    "counterName" text,
    "estimateMinMinutes" bigint,
    "estimateMaxMinutes" bigint,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "outbound_message_branch_idx" ON "outbound_message" USING btree ("branchId", "createdAt");

--
-- Class RateBucket as table rate_bucket
--
CREATE TABLE "rate_bucket" (
    "id" bigserial PRIMARY KEY,
    "key" text NOT NULL,
    "windowStart" timestamp without time zone NOT NULL,
    "hits" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "rate_bucket_key_idx" ON "rate_bucket" USING btree ("key");
CREATE INDEX "rate_bucket_window_idx" ON "rate_bucket" USING btree ("windowStart");

--
-- Class SavedPlace as table saved_place
--
CREATE TABLE "saved_place" (
    "id" bigserial PRIMARY KEY,
    "userId" bigint NOT NULL,
    "branchId" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "saved_place_user_branch_idx" ON "saved_place" USING btree ("userId", "branchId");

--
-- Class Service as table service
--
CREATE TABLE "service" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "branchId" bigint NOT NULL,
    "name" text NOT NULL,
    "avgMinutes" bigint NOT NULL,
    "isActive" boolean NOT NULL DEFAULT true,
    "price" double precision,
    "maxQueue" bigint,
    "allowsAppointments" boolean NOT NULL DEFAULT false,
    "slotMinutes" bigint,
    "slotCapacity" bigint NOT NULL DEFAULT 1
);

-- Indexes
CREATE INDEX "service_branch_idx" ON "service" USING btree ("branchId");

--
-- Class Ticket as table ticket
--
CREATE TABLE "ticket" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "branchId" bigint NOT NULL,
    "serviceId" bigint NOT NULL,
    "counterId" bigint,
    "customerId" bigint,
    "walkInName" text,
    "walkInPhone" text,
    "sentMessageTypes" json,
    "aheadWhenConfirmed" bigint,
    "source" text NOT NULL,
    "kind" text NOT NULL,
    "serviceDate" timestamp without time zone NOT NULL,
    "tokenNo" bigint NOT NULL,
    "status" text NOT NULL,
    "priority" bigint NOT NULL DEFAULT 3,
    "urgentFlag" boolean NOT NULL DEFAULT false,
    "preferredCounterId" bigint,
    "slotTime" timestamp without time zone,
    "queueEnteredAt" timestamp without time zone,
    "checkedInAt" timestamp without time zone,
    "calledAt" timestamp without time zone,
    "startedAt" timestamp without time zone,
    "completedAt" timestamp without time zone,
    "cancelledAt" timestamp without time zone,
    "heldUntil" timestamp without time zone,
    "etaMinAtJoin" bigint,
    "etaMaxAtJoin" bigint,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "ticket_token_idx" ON "ticket" USING btree ("branchId", "serviceDate", "tokenNo");
CREATE INDEX "ticket_branch_status_idx" ON "ticket" USING btree ("branchId", "status");
CREATE INDEX "ticket_customer_idx" ON "ticket" USING btree ("customerId", "status");

--
-- Class TicketEvent as table ticket_event
--
CREATE TABLE "ticket_event" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "ticketId" bigint NOT NULL,
    "fromStatus" text,
    "toStatus" text NOT NULL,
    "action" text NOT NULL,
    "byUserId" bigint,
    "at" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "ticket_event_ticket_idx" ON "ticket_event" USING btree ("ticketId");

--
-- Class Ward as table ward
--
CREATE TABLE "ward" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "branchId" bigint NOT NULL,
    "name" text NOT NULL,
    "type" text NOT NULL
);

--
-- Class CloudStorageEntry as table serverpod_cloud_storage
--
CREATE TABLE "serverpod_cloud_storage" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "addedTime" timestamp without time zone NOT NULL,
    "expiration" timestamp without time zone,
    "byteData" bytea NOT NULL,
    "verified" boolean NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_path_idx" ON "serverpod_cloud_storage" USING btree ("storageId", "path");
CREATE INDEX "serverpod_cloud_storage_expiration" ON "serverpod_cloud_storage" USING btree ("expiration");

--
-- Class CloudStorageDirectUploadEntry as table serverpod_cloud_storage_direct_upload
--
CREATE TABLE "serverpod_cloud_storage_direct_upload" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "expiration" timestamp without time zone NOT NULL,
    "authKey" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_direct_upload_storage_path" ON "serverpod_cloud_storage_direct_upload" USING btree ("storageId", "path");

--
-- Class FutureCallEntry as table serverpod_future_call
--
CREATE TABLE "serverpod_future_call" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "serializedObject" text,
    "serverId" text NOT NULL,
    "identifier" text
);

-- Indexes
CREATE INDEX "serverpod_future_call_time_idx" ON "serverpod_future_call" USING btree ("time");
CREATE INDEX "serverpod_future_call_serverId_idx" ON "serverpod_future_call" USING btree ("serverId");
CREATE INDEX "serverpod_future_call_identifier_idx" ON "serverpod_future_call" USING btree ("identifier");

--
-- Class ServerHealthConnectionInfo as table serverpod_health_connection_info
--
CREATE TABLE "serverpod_health_connection_info" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "active" bigint NOT NULL,
    "closing" bigint NOT NULL,
    "idle" bigint NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_connection_info_timestamp_idx" ON "serverpod_health_connection_info" USING btree ("timestamp", "serverId", "granularity");

--
-- Class ServerHealthMetric as table serverpod_health_metric
--
CREATE TABLE "serverpod_health_metric" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "isHealthy" boolean NOT NULL,
    "value" double precision NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_metric_timestamp_idx" ON "serverpod_health_metric" USING btree ("timestamp", "serverId", "name", "granularity");

--
-- Class LogEntry as table serverpod_log
--
CREATE TABLE "serverpod_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "reference" text,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "logLevel" bigint NOT NULL,
    "message" text NOT NULL,
    "error" text,
    "stackTrace" text,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_log_sessionLogId_idx" ON "serverpod_log" USING btree ("sessionLogId");

--
-- Class MessageLogEntry as table serverpod_message_log
--
CREATE TABLE "serverpod_message_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "serverId" text NOT NULL,
    "messageId" bigint NOT NULL,
    "endpoint" text NOT NULL,
    "messageName" text NOT NULL,
    "duration" double precision NOT NULL,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

--
-- Class MethodInfo as table serverpod_method
--
CREATE TABLE "serverpod_method" (
    "id" bigserial PRIMARY KEY,
    "endpoint" text NOT NULL,
    "method" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_method_endpoint_method_idx" ON "serverpod_method" USING btree ("endpoint", "method");

--
-- Class DatabaseMigrationVersion as table serverpod_migrations
--
CREATE TABLE "serverpod_migrations" (
    "id" bigserial PRIMARY KEY,
    "module" text NOT NULL,
    "version" text NOT NULL,
    "timestamp" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_migrations_ids" ON "serverpod_migrations" USING btree ("module");

--
-- Class QueryLogEntry as table serverpod_query_log
--
CREATE TABLE "serverpod_query_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "query" text NOT NULL,
    "duration" double precision NOT NULL,
    "numRows" bigint,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_query_log_sessionLogId_idx" ON "serverpod_query_log" USING btree ("sessionLogId");

--
-- Class ReadWriteTestEntry as table serverpod_readwrite_test
--
CREATE TABLE "serverpod_readwrite_test" (
    "id" bigserial PRIMARY KEY,
    "number" bigint NOT NULL
);

--
-- Class RuntimeSettings as table serverpod_runtime_settings
--
CREATE TABLE "serverpod_runtime_settings" (
    "id" bigserial PRIMARY KEY,
    "logSettings" json NOT NULL,
    "logSettingsOverrides" json NOT NULL,
    "logServiceCalls" boolean NOT NULL,
    "logMalformedCalls" boolean NOT NULL
);

--
-- Class SessionLogEntry as table serverpod_session_log
--
CREATE TABLE "serverpod_session_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "module" text,
    "endpoint" text,
    "method" text,
    "duration" double precision,
    "numQueries" bigint,
    "slow" boolean,
    "error" text,
    "stackTrace" text,
    "authenticatedUserId" bigint,
    "userId" text,
    "isOpen" boolean,
    "touched" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_session_log_serverid_idx" ON "serverpod_session_log" USING btree ("serverId");
CREATE INDEX "serverpod_session_log_time_idx" ON "serverpod_session_log" USING btree ("time");
CREATE INDEX "serverpod_session_log_touched_idx" ON "serverpod_session_log" USING btree ("touched");
CREATE INDEX "serverpod_session_log_isopen_idx" ON "serverpod_session_log" USING btree ("isOpen");

--
-- Class RefreshToken as table serverpod_auth_core_jwt_refresh_token
--
CREATE TABLE "serverpod_auth_core_jwt_refresh_token" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "scopeNames" json NOT NULL,
    "extraClaims" text,
    "method" text NOT NULL,
    "fixedSecret" bytea NOT NULL,
    "rotatingSecretHash" text NOT NULL,
    "lastUpdatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "serverpod_auth_core_jwt_refresh_token_last_updated_at" ON "serverpod_auth_core_jwt_refresh_token" USING btree ("lastUpdatedAt");

--
-- Class UserProfile as table serverpod_auth_core_profile
--
CREATE TABLE "serverpod_auth_core_profile" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "userName" text,
    "fullName" text,
    "email" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "imageId" uuid
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_profile_user_profile_email_auth_user_id" ON "serverpod_auth_core_profile" USING btree ("authUserId");

--
-- Class UserProfileImage as table serverpod_auth_core_profile_image
--
CREATE TABLE "serverpod_auth_core_profile_image" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "userProfileId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "url" text NOT NULL
);

--
-- Class ServerSideSession as table serverpod_auth_core_session
--
CREATE TABLE "serverpod_auth_core_session" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "scopeNames" json NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastUsedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" timestamp without time zone,
    "expireAfterUnusedFor" bigint,
    "sessionKeyHash" bytea NOT NULL,
    "sessionKeySalt" bytea NOT NULL,
    "method" text NOT NULL
);

--
-- Class AuthUser as table serverpod_auth_core_user
--
CREATE TABLE "serverpod_auth_core_user" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "createdAt" timestamp without time zone NOT NULL,
    "scopeNames" json NOT NULL,
    "blocked" boolean NOT NULL
);

--
-- Foreign relations for "bed" table
--
ALTER TABLE ONLY "bed"
    ADD CONSTRAINT "bed_fk_0"
    FOREIGN KEY("wardId")
    REFERENCES "ward"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "bed_allocation" table
--
ALTER TABLE ONLY "bed_allocation"
    ADD CONSTRAINT "bed_allocation_fk_0"
    FOREIGN KEY("bedId")
    REFERENCES "bed"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "bed_allocation"
    ADD CONSTRAINT "bed_allocation_fk_1"
    FOREIGN KEY("ticketId")
    REFERENCES "ticket"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "bed_waitlist_entry" table
--
ALTER TABLE ONLY "bed_waitlist_entry"
    ADD CONSTRAINT "bed_waitlist_entry_fk_0"
    FOREIGN KEY("wardId")
    REFERENCES "ward"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "bed_waitlist_entry"
    ADD CONSTRAINT "bed_waitlist_entry_fk_1"
    FOREIGN KEY("ticketId")
    REFERENCES "ticket"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "branch" table
--
ALTER TABLE ONLY "branch"
    ADD CONSTRAINT "branch_fk_0"
    FOREIGN KEY("businessId")
    REFERENCES "business"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "counter" table
--
ALTER TABLE ONLY "counter"
    ADD CONSTRAINT "counter_fk_0"
    FOREIGN KEY("businessId")
    REFERENCES "business"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "counter"
    ADD CONSTRAINT "counter_fk_1"
    FOREIGN KEY("branchId")
    REFERENCES "branch"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "issue_report" table
--
ALTER TABLE ONLY "issue_report"
    ADD CONSTRAINT "issue_report_fk_0"
    FOREIGN KEY("branchId")
    REFERENCES "branch"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "issue_report"
    ADD CONSTRAINT "issue_report_fk_1"
    FOREIGN KEY("ticketId")
    REFERENCES "ticket"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "membership" table
--
ALTER TABLE ONLY "membership"
    ADD CONSTRAINT "membership_fk_0"
    FOREIGN KEY("userId")
    REFERENCES "app_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "membership"
    ADD CONSTRAINT "membership_fk_1"
    FOREIGN KEY("businessId")
    REFERENCES "business"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "saved_place" table
--
ALTER TABLE ONLY "saved_place"
    ADD CONSTRAINT "saved_place_fk_0"
    FOREIGN KEY("userId")
    REFERENCES "app_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "saved_place"
    ADD CONSTRAINT "saved_place_fk_1"
    FOREIGN KEY("branchId")
    REFERENCES "branch"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "service" table
--
ALTER TABLE ONLY "service"
    ADD CONSTRAINT "service_fk_0"
    FOREIGN KEY("businessId")
    REFERENCES "business"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "service"
    ADD CONSTRAINT "service_fk_1"
    FOREIGN KEY("branchId")
    REFERENCES "branch"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "ticket" table
--
ALTER TABLE ONLY "ticket"
    ADD CONSTRAINT "ticket_fk_0"
    FOREIGN KEY("businessId")
    REFERENCES "business"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "ticket"
    ADD CONSTRAINT "ticket_fk_1"
    FOREIGN KEY("branchId")
    REFERENCES "branch"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "ticket"
    ADD CONSTRAINT "ticket_fk_2"
    FOREIGN KEY("serviceId")
    REFERENCES "service"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "ticket_event" table
--
ALTER TABLE ONLY "ticket_event"
    ADD CONSTRAINT "ticket_event_fk_0"
    FOREIGN KEY("ticketId")
    REFERENCES "ticket"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "ward" table
--
ALTER TABLE ONLY "ward"
    ADD CONSTRAINT "ward_fk_0"
    FOREIGN KEY("branchId")
    REFERENCES "branch"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_log" table
--
ALTER TABLE ONLY "serverpod_log"
    ADD CONSTRAINT "serverpod_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_message_log" table
--
ALTER TABLE ONLY "serverpod_message_log"
    ADD CONSTRAINT "serverpod_message_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_query_log" table
--
ALTER TABLE ONLY "serverpod_query_log"
    ADD CONSTRAINT "serverpod_query_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_jwt_refresh_token" table
--
ALTER TABLE ONLY "serverpod_auth_core_jwt_refresh_token"
    ADD CONSTRAINT "serverpod_auth_core_jwt_refresh_token_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_profile" table
--
ALTER TABLE ONLY "serverpod_auth_core_profile"
    ADD CONSTRAINT "serverpod_auth_core_profile_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_core_profile"
    ADD CONSTRAINT "serverpod_auth_core_profile_fk_1"
    FOREIGN KEY("imageId")
    REFERENCES "serverpod_auth_core_profile_image"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_profile_image" table
--
ALTER TABLE ONLY "serverpod_auth_core_profile_image"
    ADD CONSTRAINT "serverpod_auth_core_profile_image_fk_0"
    FOREIGN KEY("userProfileId")
    REFERENCES "serverpod_auth_core_profile"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_session" table
--
ALTER TABLE ONLY "serverpod_auth_core_session"
    ADD CONSTRAINT "serverpod_auth_core_session_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR queue
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('queue', '20261218060204890', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218060204890', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260129181112269', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129181112269', "timestamp" = now();


COMMIT;
