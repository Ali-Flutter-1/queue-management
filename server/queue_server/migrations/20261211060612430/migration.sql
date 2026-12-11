BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_user" ADD COLUMN "signedInAt" timestamp without time zone;
--
-- ACTION CREATE TABLE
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
-- ACTION CREATE TABLE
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
-- ACTION CREATE TABLE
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
-- ACTION ALTER TABLE
--
ALTER TABLE "branch" ADD COLUMN "customerChoosesStaff" boolean NOT NULL DEFAULT false;
ALTER TABLE "branch" ADD COLUMN "assignmentMode" text NOT NULL DEFAULT 'manual'::text;
ALTER TABLE "branch" ADD COLUMN "notifyChannel" text NOT NULL DEFAULT 'off'::text;
ALTER TABLE "branch" ADD COLUMN "nearTurnAt" bigint NOT NULL DEFAULT 3;
ALTER TABLE "branch" ADD COLUMN "scheduleJson" text;
ALTER TABLE "branch" ADD COLUMN "displayToken" text;
ALTER TABLE "branch" ALTER COLUMN "noShowMinutes" SET DEFAULT 10;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "business" ADD COLUMN "modules" json;
ALTER TABLE "business" ADD COLUMN "listedInDiscovery" boolean NOT NULL DEFAULT true;
ALTER TABLE "business" ADD COLUMN "ownerUserId" bigint;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "counter" ADD COLUMN "kind" text NOT NULL DEFAULT 'desk'::text;
ALTER TABLE "counter" ADD COLUMN "currentStaffId" bigint;
--
-- ACTION CREATE TABLE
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
-- ACTION ALTER TABLE
--
ALTER TABLE "membership" ADD COLUMN "branchId" bigint;
ALTER TABLE "membership" ADD COLUMN "canManageBeds" boolean NOT NULL DEFAULT false;
--
-- ACTION CREATE TABLE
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
-- ACTION CREATE TABLE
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
-- ACTION ALTER TABLE
--
ALTER TABLE "service" ADD COLUMN "price" double precision;
ALTER TABLE "service" ADD COLUMN "maxQueue" bigint;
ALTER TABLE "service" ADD COLUMN "allowsAppointments" boolean NOT NULL DEFAULT false;
ALTER TABLE "service" ADD COLUMN "slotMinutes" bigint;
ALTER TABLE "service" ADD COLUMN "slotCapacity" bigint NOT NULL DEFAULT 1;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "ticket" ADD COLUMN "walkInPhone" text;
ALTER TABLE "ticket" ADD COLUMN "sentMessageTypes" json;
ALTER TABLE "ticket" ADD COLUMN "aheadWhenConfirmed" bigint;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "ward" (
    "id" bigserial PRIMARY KEY,
    "businessId" bigint NOT NULL,
    "branchId" bigint NOT NULL,
    "name" text NOT NULL,
    "type" text NOT NULL
);

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "bed"
    ADD CONSTRAINT "bed_fk_0"
    FOREIGN KEY("wardId")
    REFERENCES "ward"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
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
-- ACTION CREATE FOREIGN KEY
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
-- ACTION CREATE FOREIGN KEY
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
-- ACTION CREATE FOREIGN KEY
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
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "ward"
    ADD CONSTRAINT "ward_fk_0"
    FOREIGN KEY("branchId")
    REFERENCES "branch"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR queue
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('queue', '20261211060612430', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261211060612430', "timestamp" = now();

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
