/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod/serverpod.dart' as _i1;
import 'package:serverpod/protocol.dart' as _i2;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i3;
import 'admin_audit_event.dart' as _i4;
import 'app_exception.dart' as _i5;
import 'app_user.dart' as _i6;
import 'bed.dart' as _i7;
import 'bed_allocation.dart' as _i8;
import 'bed_info.dart' as _i9;
import 'bed_waitlist_entry.dart' as _i10;
import 'board_row.dart' as _i11;
import 'branch.dart' as _i12;
import 'branch_card.dart' as _i13;
import 'branch_event.dart' as _i14;
import 'branch_info.dart' as _i15;
import 'business.dart' as _i16;
import 'business_listing_info.dart' as _i17;
import 'candidate_info.dart' as _i18;
import 'counter.dart' as _i19;
import 'counter_day.dart' as _i20;
import 'display_info.dart' as _i21;
import 'guest_join.dart' as _i22;
import 'idempotency_record.dart' as _i23;
import 'issue_report.dart' as _i24;
import 'me_info.dart' as _i25;
import 'membership.dart' as _i26;
import 'otp_challenge.dart' as _i27;
import 'outbound_message.dart' as _i28;
import 'overview_info.dart' as _i29;
import 'provider_info.dart' as _i30;
import 'rate_bucket.dart' as _i31;
import 'report_data.dart' as _i32;
import 'saved_place.dart' as _i33;
import 'service.dart' as _i34;
import 'service_info.dart' as _i35;
import 'serving_info.dart' as _i36;
import 'slot_info.dart' as _i37;
import 'staff_at.dart' as _i38;
import 'staff_branch_info.dart' as _i39;
import 'staff_member.dart' as _i40;
import 'stay_span.dart' as _i41;
import 'ticket.dart' as _i42;
import 'ticket_event.dart' as _i43;
import 'ticket_position.dart' as _i44;
import 'venue_info.dart' as _i45;
import 'visit_info.dart' as _i46;
import 'waitlist_info.dart' as _i47;
import 'ward.dart' as _i48;
import 'ward_info.dart' as _i49;
import 'package:queue_server/src/generated/business_listing_info.dart' as _i50;
import 'package:queue_server/src/generated/ward_info.dart' as _i51;
import 'package:queue_server/src/generated/candidate_info.dart' as _i52;
import 'package:queue_server/src/generated/branch_card.dart' as _i53;
import 'package:queue_server/src/generated/ticket.dart' as _i54;
import 'package:queue_server/src/generated/visit_info.dart' as _i55;
import 'package:queue_server/src/generated/slot_info.dart' as _i56;
import 'package:queue_server/src/generated/issue_report.dart' as _i57;
import 'package:queue_server/src/generated/business.dart' as _i58;
import 'package:queue_server/src/generated/branch.dart' as _i59;
import 'package:queue_server/src/generated/service.dart' as _i60;
import 'package:queue_server/src/generated/counter.dart' as _i61;
import 'package:queue_server/src/generated/outbound_message.dart' as _i62;
import 'package:queue_server/src/generated/staff_member.dart' as _i63;
import 'package:queue_server/src/generated/staff_branch_info.dart' as _i64;
import 'package:queue_server/src/generated/board_row.dart' as _i65;
export 'admin_audit_event.dart';
export 'app_exception.dart';
export 'app_user.dart';
export 'bed.dart';
export 'bed_allocation.dart';
export 'bed_info.dart';
export 'bed_waitlist_entry.dart';
export 'board_row.dart';
export 'branch.dart';
export 'branch_card.dart';
export 'branch_event.dart';
export 'branch_info.dart';
export 'business.dart';
export 'business_listing_info.dart';
export 'candidate_info.dart';
export 'counter.dart';
export 'counter_day.dart';
export 'display_info.dart';
export 'guest_join.dart';
export 'idempotency_record.dart';
export 'issue_report.dart';
export 'me_info.dart';
export 'membership.dart';
export 'otp_challenge.dart';
export 'outbound_message.dart';
export 'overview_info.dart';
export 'provider_info.dart';
export 'rate_bucket.dart';
export 'report_data.dart';
export 'saved_place.dart';
export 'service.dart';
export 'service_info.dart';
export 'serving_info.dart';
export 'slot_info.dart';
export 'staff_at.dart';
export 'staff_branch_info.dart';
export 'staff_member.dart';
export 'stay_span.dart';
export 'ticket.dart';
export 'ticket_event.dart';
export 'ticket_position.dart';
export 'venue_info.dart';
export 'visit_info.dart';
export 'waitlist_info.dart';
export 'ward.dart';
export 'ward_info.dart';

class Protocol extends _i1.SerializationManagerServer {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static final List<_i2.TableDefinition> targetTableDefinitions = [
    _i2.TableDefinition(
      name: 'admin_audit_event',
      dartName: 'AdminAuditEvent',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'admin_audit_event_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'actorUserId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'action',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'fromValue',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'toValue',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'at',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'admin_audit_event_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'admin_audit_business_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'businessId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'at',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_user',
      dartName: 'AppUser',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_user_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'authUserId',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _i2.ColumnDefinition(
          name: 'phone',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'isPlatformAdmin',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'signedInAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_user_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_user_auth_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'app_user_phone_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'phone',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'bed',
      dartName: 'Bed',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'bed_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'wardId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'label',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'reservedForTicketId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'bed_fk_0',
          columns: ['wardId'],
          referenceTable: 'ward',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'bed_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'bed_ward_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'wardId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'bed_allocation',
      dartName: 'BedAllocation',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'bed_allocation_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'bedId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'ticketId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'startedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'endedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'assignedBy',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'bed_allocation_fk_0',
          columns: ['bedId'],
          referenceTable: 'bed',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'bed_allocation_fk_1',
          columns: ['ticketId'],
          referenceTable: 'ticket',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'bed_allocation_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'bed_allocation_bed_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'bedId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'bed_allocation_ticket_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'ticketId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'bed_waitlist_entry',
      dartName: 'BedWaitlistEntry',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'bed_waitlist_entry_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'wardId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'ticketId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'addedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'offeredBedId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'bed_waitlist_entry_fk_0',
          columns: ['wardId'],
          referenceTable: 'ward',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'bed_waitlist_entry_fk_1',
          columns: ['ticketId'],
          referenceTable: 'ticket',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'bed_waitlist_entry_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'bed_waitlist_ward_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'wardId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'branch',
      dartName: 'Branch',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'branch_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'address',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'\'::text',
        ),
        _i2.ColumnDefinition(
          name: 'lat',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'lng',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'utcOffsetMinutes',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '300',
        ),
        _i2.ColumnDefinition(
          name: 'requireCheckIn',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _i2.ColumnDefinition(
          name: 'noShowMinutes',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '10',
        ),
        _i2.ColumnDefinition(
          name: 'customerChoosesStaff',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _i2.ColumnDefinition(
          name: 'assignmentMode',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'manual\'::text',
        ),
        _i2.ColumnDefinition(
          name: 'notifyChannel',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'off\'::text',
        ),
        _i2.ColumnDefinition(
          name: 'nearTurnAt',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '3',
        ),
        _i2.ColumnDefinition(
          name: 'scheduleJson',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'displayToken',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'branch_fk_0',
          columns: ['businessId'],
          referenceTable: 'business',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'branch_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'branch_business_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'businessId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'business',
      dartName: 'Business',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'business_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'slug',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'type',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'modules',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'listedInDiscovery',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _i2.ColumnDefinition(
          name: 'ownerUserId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'business_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'business_slug_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'slug',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'counter',
      dartName: 'Counter',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'counter_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'branchId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'serviceIds',
          columnType: _i2.ColumnType.json,
          isNullable: false,
          dartType: 'List<int>',
        ),
        _i2.ColumnDefinition(
          name: 'kind',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'desk\'::text',
        ),
        _i2.ColumnDefinition(
          name: 'currentStaffId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'counter_fk_0',
          columns: ['businessId'],
          referenceTable: 'business',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'counter_fk_1',
          columns: ['branchId'],
          referenceTable: 'branch',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'counter_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'counter_branch_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'branchId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'idempotency_record',
      dartName: 'IdempotencyRecord',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'idempotency_record_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'key',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'userId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'operation',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'resultId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'idempotency_record_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'idempotency_key_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'key',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'issue_report',
      dartName: 'IssueReport',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'issue_report_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'branchId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'ticketId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'tokenNo',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'kind',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'serviceName',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'note',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'issue_report_fk_0',
          columns: ['branchId'],
          referenceTable: 'branch',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'issue_report_fk_1',
          columns: ['ticketId'],
          referenceTable: 'ticket',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'issue_report_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'issue_report_ticket_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'ticketId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'issue_report_branch_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'branchId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'membership',
      dartName: 'Membership',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'membership_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'userId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'role',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'branchId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'canManageBeds',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'membership_fk_0',
          columns: ['userId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'membership_fk_1',
          columns: ['businessId'],
          referenceTable: 'business',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'membership_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'membership_user_business_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'businessId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'otp_challenge',
      dartName: 'OtpChallenge',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'otp_challenge_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'phone',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'codeHash',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'expiresAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'attempts',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'otp_challenge_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'otp_phone_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'phone',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'outbound_message',
      dartName: 'OutboundMessage',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'outbound_message_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'branchId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'ticketId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'tokenNo',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'channel',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'type',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'to',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'peopleAhead',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'counterName',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'estimateMinMinutes',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'estimateMaxMinutes',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'outbound_message_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'outbound_message_branch_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'branchId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'rate_bucket',
      dartName: 'RateBucket',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'rate_bucket_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'key',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'windowStart',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'hits',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'rate_bucket_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'rate_bucket_key_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'key',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'rate_bucket_window_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'windowStart',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'saved_place',
      dartName: 'SavedPlace',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'saved_place_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'userId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'branchId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'saved_place_fk_0',
          columns: ['userId'],
          referenceTable: 'app_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'saved_place_fk_1',
          columns: ['branchId'],
          referenceTable: 'branch',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'saved_place_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'saved_place_user_branch_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'branchId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'service',
      dartName: 'Service',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'service_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'branchId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'avgMinutes',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'isActive',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _i2.ColumnDefinition(
          name: 'price',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'maxQueue',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'allowsAppointments',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _i2.ColumnDefinition(
          name: 'slotMinutes',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'slotCapacity',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'service_fk_0',
          columns: ['businessId'],
          referenceTable: 'business',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'service_fk_1',
          columns: ['branchId'],
          referenceTable: 'branch',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'service_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'service_branch_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'branchId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'ticket',
      dartName: 'Ticket',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'ticket_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'branchId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'serviceId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'counterId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'customerId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'walkInName',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'walkInPhone',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'sentMessageTypes',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'aheadWhenConfirmed',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'source',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'kind',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'serviceDate',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'tokenNo',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'priority',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '3',
        ),
        _i2.ColumnDefinition(
          name: 'urgentFlag',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _i2.ColumnDefinition(
          name: 'preferredCounterId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'slotTime',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'queueEnteredAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'checkedInAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'calledAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'startedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'completedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'cancelledAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'heldUntil',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'etaMinAtJoin',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'etaMaxAtJoin',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'ticket_fk_0',
          columns: ['businessId'],
          referenceTable: 'business',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'ticket_fk_1',
          columns: ['branchId'],
          referenceTable: 'branch',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'ticket_fk_2',
          columns: ['serviceId'],
          referenceTable: 'service',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'ticket_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'ticket_token_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'branchId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'serviceDate',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'tokenNo',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'ticket_branch_status_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'branchId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'ticket_customer_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'customerId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'ticket_event',
      dartName: 'TicketEvent',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'ticket_event_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'ticketId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'fromStatus',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'toStatus',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'action',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'byUserId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'at',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'ticket_event_fk_0',
          columns: ['ticketId'],
          referenceTable: 'ticket',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'ticket_event_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'ticket_event_ticket_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'ticketId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'ward',
      dartName: 'Ward',
      schema: 'public',
      module: 'queue',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'ward_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'businessId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'branchId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'type',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'ward_fk_0',
          columns: ['branchId'],
          referenceTable: 'branch',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'ward_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
      ],
      managed: true,
    ),
    ..._i3.Protocol.targetTableDefinitions,
    ..._i2.Protocol.targetTableDefinitions,
  ];

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i4.AdminAuditEvent) {
      return _i4.AdminAuditEvent.fromJson(data) as T;
    }
    if (t == _i5.AppException) {
      return _i5.AppException.fromJson(data) as T;
    }
    if (t == _i6.AppUser) {
      return _i6.AppUser.fromJson(data) as T;
    }
    if (t == _i7.Bed) {
      return _i7.Bed.fromJson(data) as T;
    }
    if (t == _i8.BedAllocation) {
      return _i8.BedAllocation.fromJson(data) as T;
    }
    if (t == _i9.BedInfo) {
      return _i9.BedInfo.fromJson(data) as T;
    }
    if (t == _i10.BedWaitlistEntry) {
      return _i10.BedWaitlistEntry.fromJson(data) as T;
    }
    if (t == _i11.BoardRow) {
      return _i11.BoardRow.fromJson(data) as T;
    }
    if (t == _i12.Branch) {
      return _i12.Branch.fromJson(data) as T;
    }
    if (t == _i13.BranchCard) {
      return _i13.BranchCard.fromJson(data) as T;
    }
    if (t == _i14.BranchEvent) {
      return _i14.BranchEvent.fromJson(data) as T;
    }
    if (t == _i15.BranchInfo) {
      return _i15.BranchInfo.fromJson(data) as T;
    }
    if (t == _i16.Business) {
      return _i16.Business.fromJson(data) as T;
    }
    if (t == _i17.BusinessListingInfo) {
      return _i17.BusinessListingInfo.fromJson(data) as T;
    }
    if (t == _i18.CandidateInfo) {
      return _i18.CandidateInfo.fromJson(data) as T;
    }
    if (t == _i19.Counter) {
      return _i19.Counter.fromJson(data) as T;
    }
    if (t == _i20.CounterDay) {
      return _i20.CounterDay.fromJson(data) as T;
    }
    if (t == _i21.DisplayInfo) {
      return _i21.DisplayInfo.fromJson(data) as T;
    }
    if (t == _i22.GuestJoin) {
      return _i22.GuestJoin.fromJson(data) as T;
    }
    if (t == _i23.IdempotencyRecord) {
      return _i23.IdempotencyRecord.fromJson(data) as T;
    }
    if (t == _i24.IssueReport) {
      return _i24.IssueReport.fromJson(data) as T;
    }
    if (t == _i25.MeInfo) {
      return _i25.MeInfo.fromJson(data) as T;
    }
    if (t == _i26.Membership) {
      return _i26.Membership.fromJson(data) as T;
    }
    if (t == _i27.OtpChallenge) {
      return _i27.OtpChallenge.fromJson(data) as T;
    }
    if (t == _i28.OutboundMessage) {
      return _i28.OutboundMessage.fromJson(data) as T;
    }
    if (t == _i29.OverviewInfo) {
      return _i29.OverviewInfo.fromJson(data) as T;
    }
    if (t == _i30.ProviderInfo) {
      return _i30.ProviderInfo.fromJson(data) as T;
    }
    if (t == _i31.RateBucket) {
      return _i31.RateBucket.fromJson(data) as T;
    }
    if (t == _i32.ReportData) {
      return _i32.ReportData.fromJson(data) as T;
    }
    if (t == _i33.SavedPlace) {
      return _i33.SavedPlace.fromJson(data) as T;
    }
    if (t == _i34.Service) {
      return _i34.Service.fromJson(data) as T;
    }
    if (t == _i35.ServiceInfo) {
      return _i35.ServiceInfo.fromJson(data) as T;
    }
    if (t == _i36.ServingInfo) {
      return _i36.ServingInfo.fromJson(data) as T;
    }
    if (t == _i37.SlotInfo) {
      return _i37.SlotInfo.fromJson(data) as T;
    }
    if (t == _i38.StaffAt) {
      return _i38.StaffAt.fromJson(data) as T;
    }
    if (t == _i39.StaffBranchInfo) {
      return _i39.StaffBranchInfo.fromJson(data) as T;
    }
    if (t == _i40.StaffMember) {
      return _i40.StaffMember.fromJson(data) as T;
    }
    if (t == _i41.StaySpan) {
      return _i41.StaySpan.fromJson(data) as T;
    }
    if (t == _i42.Ticket) {
      return _i42.Ticket.fromJson(data) as T;
    }
    if (t == _i43.TicketEvent) {
      return _i43.TicketEvent.fromJson(data) as T;
    }
    if (t == _i44.TicketPosition) {
      return _i44.TicketPosition.fromJson(data) as T;
    }
    if (t == _i45.VenueInfo) {
      return _i45.VenueInfo.fromJson(data) as T;
    }
    if (t == _i46.VisitInfo) {
      return _i46.VisitInfo.fromJson(data) as T;
    }
    if (t == _i47.WaitlistInfo) {
      return _i47.WaitlistInfo.fromJson(data) as T;
    }
    if (t == _i48.Ward) {
      return _i48.Ward.fromJson(data) as T;
    }
    if (t == _i49.WardInfo) {
      return _i49.WardInfo.fromJson(data) as T;
    }
    if (t == _i1.getType<_i4.AdminAuditEvent?>()) {
      return (data != null ? _i4.AdminAuditEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.AppException?>()) {
      return (data != null ? _i5.AppException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.AppUser?>()) {
      return (data != null ? _i6.AppUser.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.Bed?>()) {
      return (data != null ? _i7.Bed.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.BedAllocation?>()) {
      return (data != null ? _i8.BedAllocation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.BedInfo?>()) {
      return (data != null ? _i9.BedInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.BedWaitlistEntry?>()) {
      return (data != null ? _i10.BedWaitlistEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.BoardRow?>()) {
      return (data != null ? _i11.BoardRow.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.Branch?>()) {
      return (data != null ? _i12.Branch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.BranchCard?>()) {
      return (data != null ? _i13.BranchCard.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.BranchEvent?>()) {
      return (data != null ? _i14.BranchEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.BranchInfo?>()) {
      return (data != null ? _i15.BranchInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.Business?>()) {
      return (data != null ? _i16.Business.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.BusinessListingInfo?>()) {
      return (data != null ? _i17.BusinessListingInfo.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i18.CandidateInfo?>()) {
      return (data != null ? _i18.CandidateInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.Counter?>()) {
      return (data != null ? _i19.Counter.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.CounterDay?>()) {
      return (data != null ? _i20.CounterDay.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.DisplayInfo?>()) {
      return (data != null ? _i21.DisplayInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.GuestJoin?>()) {
      return (data != null ? _i22.GuestJoin.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.IdempotencyRecord?>()) {
      return (data != null ? _i23.IdempotencyRecord.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.IssueReport?>()) {
      return (data != null ? _i24.IssueReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i25.MeInfo?>()) {
      return (data != null ? _i25.MeInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.Membership?>()) {
      return (data != null ? _i26.Membership.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i27.OtpChallenge?>()) {
      return (data != null ? _i27.OtpChallenge.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.OutboundMessage?>()) {
      return (data != null ? _i28.OutboundMessage.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.OverviewInfo?>()) {
      return (data != null ? _i29.OverviewInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i30.ProviderInfo?>()) {
      return (data != null ? _i30.ProviderInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.RateBucket?>()) {
      return (data != null ? _i31.RateBucket.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.ReportData?>()) {
      return (data != null ? _i32.ReportData.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.SavedPlace?>()) {
      return (data != null ? _i33.SavedPlace.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.Service?>()) {
      return (data != null ? _i34.Service.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.ServiceInfo?>()) {
      return (data != null ? _i35.ServiceInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.ServingInfo?>()) {
      return (data != null ? _i36.ServingInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.SlotInfo?>()) {
      return (data != null ? _i37.SlotInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i38.StaffAt?>()) {
      return (data != null ? _i38.StaffAt.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.StaffBranchInfo?>()) {
      return (data != null ? _i39.StaffBranchInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i40.StaffMember?>()) {
      return (data != null ? _i40.StaffMember.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i41.StaySpan?>()) {
      return (data != null ? _i41.StaySpan.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i42.Ticket?>()) {
      return (data != null ? _i42.Ticket.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.TicketEvent?>()) {
      return (data != null ? _i43.TicketEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i44.TicketPosition?>()) {
      return (data != null ? _i44.TicketPosition.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.VenueInfo?>()) {
      return (data != null ? _i45.VenueInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i46.VisitInfo?>()) {
      return (data != null ? _i46.VisitInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i47.WaitlistInfo?>()) {
      return (data != null ? _i47.WaitlistInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i48.Ward?>()) {
      return (data != null ? _i48.Ward.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i49.WardInfo?>()) {
      return (data != null ? _i49.WardInfo.fromJson(data) : null) as T;
    }
    if (t == List<_i35.ServiceInfo>) {
      return (data as List)
              .map((e) => deserialize<_i35.ServiceInfo>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i36.ServingInfo>) {
      return (data as List)
              .map((e) => deserialize<_i36.ServingInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i38.StaffAt>) {
      return (data as List).map((e) => deserialize<_i38.StaffAt>(e)).toList()
          as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    if (t == List<_i45.VenueInfo>) {
      return (data as List).map((e) => deserialize<_i45.VenueInfo>(e)).toList()
          as T;
    }
    if (t == List<_i42.Ticket>) {
      return (data as List).map((e) => deserialize<_i42.Ticket>(e)).toList()
          as T;
    }
    if (t == List<_i34.Service>) {
      return (data as List).map((e) => deserialize<_i34.Service>(e)).toList()
          as T;
    }
    if (t == List<_i19.Counter>) {
      return (data as List).map((e) => deserialize<_i19.Counter>(e)).toList()
          as T;
    }
    if (t == List<_i41.StaySpan>) {
      return (data as List).map((e) => deserialize<_i41.StaySpan>(e)).toList()
          as T;
    }
    if (t == List<_i30.ProviderInfo>) {
      return (data as List)
              .map((e) => deserialize<_i30.ProviderInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i9.BedInfo>) {
      return (data as List).map((e) => deserialize<_i9.BedInfo>(e)).toList()
          as T;
    }
    if (t == List<_i47.WaitlistInfo>) {
      return (data as List)
              .map((e) => deserialize<_i47.WaitlistInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i50.BusinessListingInfo>) {
      return (data as List)
              .map((e) => deserialize<_i50.BusinessListingInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i51.WardInfo>) {
      return (data as List).map((e) => deserialize<_i51.WardInfo>(e)).toList()
          as T;
    }
    if (t == List<_i52.CandidateInfo>) {
      return (data as List)
              .map((e) => deserialize<_i52.CandidateInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i53.BranchCard>) {
      return (data as List).map((e) => deserialize<_i53.BranchCard>(e)).toList()
          as T;
    }
    if (t == List<_i54.Ticket>) {
      return (data as List).map((e) => deserialize<_i54.Ticket>(e)).toList()
          as T;
    }
    if (t == List<_i55.VisitInfo>) {
      return (data as List).map((e) => deserialize<_i55.VisitInfo>(e)).toList()
          as T;
    }
    if (t == List<_i56.SlotInfo>) {
      return (data as List).map((e) => deserialize<_i56.SlotInfo>(e)).toList()
          as T;
    }
    if (t == List<_i57.IssueReport>) {
      return (data as List)
              .map((e) => deserialize<_i57.IssueReport>(e))
              .toList()
          as T;
    }
    if (t == List<_i58.Business>) {
      return (data as List).map((e) => deserialize<_i58.Business>(e)).toList()
          as T;
    }
    if (t == List<_i59.Branch>) {
      return (data as List).map((e) => deserialize<_i59.Branch>(e)).toList()
          as T;
    }
    if (t == List<_i60.Service>) {
      return (data as List).map((e) => deserialize<_i60.Service>(e)).toList()
          as T;
    }
    if (t == List<_i61.Counter>) {
      return (data as List).map((e) => deserialize<_i61.Counter>(e)).toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i62.OutboundMessage>) {
      return (data as List)
              .map((e) => deserialize<_i62.OutboundMessage>(e))
              .toList()
          as T;
    }
    if (t == List<_i63.StaffMember>) {
      return (data as List)
              .map((e) => deserialize<_i63.StaffMember>(e))
              .toList()
          as T;
    }
    if (t == List<_i64.StaffBranchInfo>) {
      return (data as List)
              .map((e) => deserialize<_i64.StaffBranchInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i65.BoardRow>) {
      return (data as List).map((e) => deserialize<_i65.BoardRow>(e)).toList()
          as T;
    }
    try {
      return _i3.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i2.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i4.AdminAuditEvent => 'AdminAuditEvent',
      _i5.AppException => 'AppException',
      _i6.AppUser => 'AppUser',
      _i7.Bed => 'Bed',
      _i8.BedAllocation => 'BedAllocation',
      _i9.BedInfo => 'BedInfo',
      _i10.BedWaitlistEntry => 'BedWaitlistEntry',
      _i11.BoardRow => 'BoardRow',
      _i12.Branch => 'Branch',
      _i13.BranchCard => 'BranchCard',
      _i14.BranchEvent => 'BranchEvent',
      _i15.BranchInfo => 'BranchInfo',
      _i16.Business => 'Business',
      _i17.BusinessListingInfo => 'BusinessListingInfo',
      _i18.CandidateInfo => 'CandidateInfo',
      _i19.Counter => 'Counter',
      _i20.CounterDay => 'CounterDay',
      _i21.DisplayInfo => 'DisplayInfo',
      _i22.GuestJoin => 'GuestJoin',
      _i23.IdempotencyRecord => 'IdempotencyRecord',
      _i24.IssueReport => 'IssueReport',
      _i25.MeInfo => 'MeInfo',
      _i26.Membership => 'Membership',
      _i27.OtpChallenge => 'OtpChallenge',
      _i28.OutboundMessage => 'OutboundMessage',
      _i29.OverviewInfo => 'OverviewInfo',
      _i30.ProviderInfo => 'ProviderInfo',
      _i31.RateBucket => 'RateBucket',
      _i32.ReportData => 'ReportData',
      _i33.SavedPlace => 'SavedPlace',
      _i34.Service => 'Service',
      _i35.ServiceInfo => 'ServiceInfo',
      _i36.ServingInfo => 'ServingInfo',
      _i37.SlotInfo => 'SlotInfo',
      _i38.StaffAt => 'StaffAt',
      _i39.StaffBranchInfo => 'StaffBranchInfo',
      _i40.StaffMember => 'StaffMember',
      _i41.StaySpan => 'StaySpan',
      _i42.Ticket => 'Ticket',
      _i43.TicketEvent => 'TicketEvent',
      _i44.TicketPosition => 'TicketPosition',
      _i45.VenueInfo => 'VenueInfo',
      _i46.VisitInfo => 'VisitInfo',
      _i47.WaitlistInfo => 'WaitlistInfo',
      _i48.Ward => 'Ward',
      _i49.WardInfo => 'WardInfo',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('queue.', '');
    }

    switch (data) {
      case _i4.AdminAuditEvent():
        return 'AdminAuditEvent';
      case _i5.AppException():
        return 'AppException';
      case _i6.AppUser():
        return 'AppUser';
      case _i7.Bed():
        return 'Bed';
      case _i8.BedAllocation():
        return 'BedAllocation';
      case _i9.BedInfo():
        return 'BedInfo';
      case _i10.BedWaitlistEntry():
        return 'BedWaitlistEntry';
      case _i11.BoardRow():
        return 'BoardRow';
      case _i12.Branch():
        return 'Branch';
      case _i13.BranchCard():
        return 'BranchCard';
      case _i14.BranchEvent():
        return 'BranchEvent';
      case _i15.BranchInfo():
        return 'BranchInfo';
      case _i16.Business():
        return 'Business';
      case _i17.BusinessListingInfo():
        return 'BusinessListingInfo';
      case _i18.CandidateInfo():
        return 'CandidateInfo';
      case _i19.Counter():
        return 'Counter';
      case _i20.CounterDay():
        return 'CounterDay';
      case _i21.DisplayInfo():
        return 'DisplayInfo';
      case _i22.GuestJoin():
        return 'GuestJoin';
      case _i23.IdempotencyRecord():
        return 'IdempotencyRecord';
      case _i24.IssueReport():
        return 'IssueReport';
      case _i25.MeInfo():
        return 'MeInfo';
      case _i26.Membership():
        return 'Membership';
      case _i27.OtpChallenge():
        return 'OtpChallenge';
      case _i28.OutboundMessage():
        return 'OutboundMessage';
      case _i29.OverviewInfo():
        return 'OverviewInfo';
      case _i30.ProviderInfo():
        return 'ProviderInfo';
      case _i31.RateBucket():
        return 'RateBucket';
      case _i32.ReportData():
        return 'ReportData';
      case _i33.SavedPlace():
        return 'SavedPlace';
      case _i34.Service():
        return 'Service';
      case _i35.ServiceInfo():
        return 'ServiceInfo';
      case _i36.ServingInfo():
        return 'ServingInfo';
      case _i37.SlotInfo():
        return 'SlotInfo';
      case _i38.StaffAt():
        return 'StaffAt';
      case _i39.StaffBranchInfo():
        return 'StaffBranchInfo';
      case _i40.StaffMember():
        return 'StaffMember';
      case _i41.StaySpan():
        return 'StaySpan';
      case _i42.Ticket():
        return 'Ticket';
      case _i43.TicketEvent():
        return 'TicketEvent';
      case _i44.TicketPosition():
        return 'TicketPosition';
      case _i45.VenueInfo():
        return 'VenueInfo';
      case _i46.VisitInfo():
        return 'VisitInfo';
      case _i47.WaitlistInfo():
        return 'WaitlistInfo';
      case _i48.Ward():
        return 'Ward';
      case _i49.WardInfo():
        return 'WardInfo';
    }
    className = _i2.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod.$className';
    }
    className = _i3.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AdminAuditEvent') {
      return deserialize<_i4.AdminAuditEvent>(data['data']);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_i5.AppException>(data['data']);
    }
    if (dataClassName == 'AppUser') {
      return deserialize<_i6.AppUser>(data['data']);
    }
    if (dataClassName == 'Bed') {
      return deserialize<_i7.Bed>(data['data']);
    }
    if (dataClassName == 'BedAllocation') {
      return deserialize<_i8.BedAllocation>(data['data']);
    }
    if (dataClassName == 'BedInfo') {
      return deserialize<_i9.BedInfo>(data['data']);
    }
    if (dataClassName == 'BedWaitlistEntry') {
      return deserialize<_i10.BedWaitlistEntry>(data['data']);
    }
    if (dataClassName == 'BoardRow') {
      return deserialize<_i11.BoardRow>(data['data']);
    }
    if (dataClassName == 'Branch') {
      return deserialize<_i12.Branch>(data['data']);
    }
    if (dataClassName == 'BranchCard') {
      return deserialize<_i13.BranchCard>(data['data']);
    }
    if (dataClassName == 'BranchEvent') {
      return deserialize<_i14.BranchEvent>(data['data']);
    }
    if (dataClassName == 'BranchInfo') {
      return deserialize<_i15.BranchInfo>(data['data']);
    }
    if (dataClassName == 'Business') {
      return deserialize<_i16.Business>(data['data']);
    }
    if (dataClassName == 'BusinessListingInfo') {
      return deserialize<_i17.BusinessListingInfo>(data['data']);
    }
    if (dataClassName == 'CandidateInfo') {
      return deserialize<_i18.CandidateInfo>(data['data']);
    }
    if (dataClassName == 'Counter') {
      return deserialize<_i19.Counter>(data['data']);
    }
    if (dataClassName == 'CounterDay') {
      return deserialize<_i20.CounterDay>(data['data']);
    }
    if (dataClassName == 'DisplayInfo') {
      return deserialize<_i21.DisplayInfo>(data['data']);
    }
    if (dataClassName == 'GuestJoin') {
      return deserialize<_i22.GuestJoin>(data['data']);
    }
    if (dataClassName == 'IdempotencyRecord') {
      return deserialize<_i23.IdempotencyRecord>(data['data']);
    }
    if (dataClassName == 'IssueReport') {
      return deserialize<_i24.IssueReport>(data['data']);
    }
    if (dataClassName == 'MeInfo') {
      return deserialize<_i25.MeInfo>(data['data']);
    }
    if (dataClassName == 'Membership') {
      return deserialize<_i26.Membership>(data['data']);
    }
    if (dataClassName == 'OtpChallenge') {
      return deserialize<_i27.OtpChallenge>(data['data']);
    }
    if (dataClassName == 'OutboundMessage') {
      return deserialize<_i28.OutboundMessage>(data['data']);
    }
    if (dataClassName == 'OverviewInfo') {
      return deserialize<_i29.OverviewInfo>(data['data']);
    }
    if (dataClassName == 'ProviderInfo') {
      return deserialize<_i30.ProviderInfo>(data['data']);
    }
    if (dataClassName == 'RateBucket') {
      return deserialize<_i31.RateBucket>(data['data']);
    }
    if (dataClassName == 'ReportData') {
      return deserialize<_i32.ReportData>(data['data']);
    }
    if (dataClassName == 'SavedPlace') {
      return deserialize<_i33.SavedPlace>(data['data']);
    }
    if (dataClassName == 'Service') {
      return deserialize<_i34.Service>(data['data']);
    }
    if (dataClassName == 'ServiceInfo') {
      return deserialize<_i35.ServiceInfo>(data['data']);
    }
    if (dataClassName == 'ServingInfo') {
      return deserialize<_i36.ServingInfo>(data['data']);
    }
    if (dataClassName == 'SlotInfo') {
      return deserialize<_i37.SlotInfo>(data['data']);
    }
    if (dataClassName == 'StaffAt') {
      return deserialize<_i38.StaffAt>(data['data']);
    }
    if (dataClassName == 'StaffBranchInfo') {
      return deserialize<_i39.StaffBranchInfo>(data['data']);
    }
    if (dataClassName == 'StaffMember') {
      return deserialize<_i40.StaffMember>(data['data']);
    }
    if (dataClassName == 'StaySpan') {
      return deserialize<_i41.StaySpan>(data['data']);
    }
    if (dataClassName == 'Ticket') {
      return deserialize<_i42.Ticket>(data['data']);
    }
    if (dataClassName == 'TicketEvent') {
      return deserialize<_i43.TicketEvent>(data['data']);
    }
    if (dataClassName == 'TicketPosition') {
      return deserialize<_i44.TicketPosition>(data['data']);
    }
    if (dataClassName == 'VenueInfo') {
      return deserialize<_i45.VenueInfo>(data['data']);
    }
    if (dataClassName == 'VisitInfo') {
      return deserialize<_i46.VisitInfo>(data['data']);
    }
    if (dataClassName == 'WaitlistInfo') {
      return deserialize<_i47.WaitlistInfo>(data['data']);
    }
    if (dataClassName == 'Ward') {
      return deserialize<_i48.Ward>(data['data']);
    }
    if (dataClassName == 'WardInfo') {
      return deserialize<_i49.WardInfo>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _i2.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i3.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  @override
  _i1.Table? getTableForType(Type t) {
    {
      var table = _i3.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i2.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i4.AdminAuditEvent:
        return _i4.AdminAuditEvent.t;
      case _i6.AppUser:
        return _i6.AppUser.t;
      case _i7.Bed:
        return _i7.Bed.t;
      case _i8.BedAllocation:
        return _i8.BedAllocation.t;
      case _i10.BedWaitlistEntry:
        return _i10.BedWaitlistEntry.t;
      case _i12.Branch:
        return _i12.Branch.t;
      case _i16.Business:
        return _i16.Business.t;
      case _i19.Counter:
        return _i19.Counter.t;
      case _i23.IdempotencyRecord:
        return _i23.IdempotencyRecord.t;
      case _i24.IssueReport:
        return _i24.IssueReport.t;
      case _i26.Membership:
        return _i26.Membership.t;
      case _i27.OtpChallenge:
        return _i27.OtpChallenge.t;
      case _i28.OutboundMessage:
        return _i28.OutboundMessage.t;
      case _i31.RateBucket:
        return _i31.RateBucket.t;
      case _i33.SavedPlace:
        return _i33.SavedPlace.t;
      case _i34.Service:
        return _i34.Service.t;
      case _i42.Ticket:
        return _i42.Ticket.t;
      case _i43.TicketEvent:
        return _i43.TicketEvent.t;
      case _i48.Ward:
        return _i48.Ward.t;
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'queue';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _i3.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
