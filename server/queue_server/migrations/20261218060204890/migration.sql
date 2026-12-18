BEGIN;

--
-- ACTION CREATE TABLE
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
