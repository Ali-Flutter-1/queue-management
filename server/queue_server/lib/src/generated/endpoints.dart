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
import '../auth/jwt_refresh_endpoint.dart' as _i2;
import '../endpoints/account_endpoint.dart' as _i3;
import '../endpoints/admin_endpoint.dart' as _i4;
import '../endpoints/bed_endpoint.dart' as _i5;
import '../endpoints/discovery_endpoint.dart' as _i6;
import '../endpoints/guest_endpoint.dart' as _i7;
import '../endpoints/phone_auth_endpoint.dart' as _i8;
import '../endpoints/queue_endpoint.dart' as _i9;
import '../endpoints/report_endpoint.dart' as _i10;
import '../endpoints/setup_endpoint.dart' as _i11;
import '../endpoints/staff_queue_endpoint.dart' as _i12;
import 'package:queue_server/src/generated/service.dart' as _i13;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i14;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'jwtRefresh': _i2.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'account': _i3.AccountEndpoint()
        ..initialize(
          server,
          'account',
          null,
        ),
      'admin': _i4.AdminEndpoint()
        ..initialize(
          server,
          'admin',
          null,
        ),
      'bed': _i5.BedEndpoint()
        ..initialize(
          server,
          'bed',
          null,
        ),
      'discovery': _i6.DiscoveryEndpoint()
        ..initialize(
          server,
          'discovery',
          null,
        ),
      'guest': _i7.GuestEndpoint()
        ..initialize(
          server,
          'guest',
          null,
        ),
      'phoneAuth': _i8.PhoneAuthEndpoint()
        ..initialize(
          server,
          'phoneAuth',
          null,
        ),
      'queue': _i9.QueueEndpoint()
        ..initialize(
          server,
          'queue',
          null,
        ),
      'report': _i10.ReportEndpoint()
        ..initialize(
          server,
          'report',
          null,
        ),
      'setup': _i11.SetupEndpoint()
        ..initialize(
          server,
          'setup',
          null,
        ),
      'staffQueue': _i12.StaffQueueEndpoint()
        ..initialize(
          server,
          'staffQueue',
          null,
        ),
    };
    connectors['jwtRefresh'] = _i1.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _i1.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _i1.ParameterDescription(
              name: 'refreshToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['jwtRefresh'] as _i2.JwtRefreshEndpoint)
                  .refreshAccessToken(
                    session,
                    refreshToken: params['refreshToken'],
                  ),
        ),
      },
    );
    connectors['account'] = _i1.EndpointConnector(
      name: 'account',
      endpoint: endpoints['account']!,
      methodConnectors: {
        'me': _i1.MethodConnector(
          name: 'me',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['account'] as _i3.AccountEndpoint).me(session),
        ),
      },
    );
    connectors['admin'] = _i1.EndpointConnector(
      name: 'admin',
      endpoint: endpoints['admin']!,
      methodConnectors: {
        'businesses': _i1.MethodConnector(
          name: 'businesses',
          params: {
            'status': _i1.ParameterDescription(
              name: 'status',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).businesses(
                session,
                params['status'],
              ),
        ),
        'overview': _i1.MethodConnector(
          name: 'overview',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).overview(session),
        ),
        'setBusinessStatus': _i1.MethodConnector(
          name: 'setBusinessStatus',
          params: {
            'businessId': _i1.ParameterDescription(
              name: 'businessId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'status': _i1.ParameterDescription(
              name: 'status',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).setBusinessStatus(
                    session,
                    params['businessId'],
                    params['status'],
                    params['idempotencyKey'],
                  ),
        ),
      },
    );
    connectors['bed'] = _i1.EndpointConnector(
      name: 'bed',
      endpoint: endpoints['bed']!,
      methodConnectors: {
        'bedBoard': _i1.MethodConnector(
          name: 'bedBoard',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).bedBoard(
                session,
                params['branchId'],
              ),
        ),
        'admissionCandidates': _i1.MethodConnector(
          name: 'admissionCandidates',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['bed'] as _i5.BedEndpoint).admissionCandidates(
                    session,
                    params['branchId'],
                  ),
        ),
        'saveWard': _i1.MethodConnector(
          name: 'saveWard',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'type': _i1.ParameterDescription(
              name: 'type',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).saveWard(
                session,
                params['id'],
                params['branchId'],
                params['name'],
                params['type'],
                params['idempotencyKey'],
              ),
        ),
        'addBed': _i1.MethodConnector(
          name: 'addBed',
          params: {
            'wardId': _i1.ParameterDescription(
              name: 'wardId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'label': _i1.ParameterDescription(
              name: 'label',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).addBed(
                session,
                params['wardId'],
                params['label'],
                params['idempotencyKey'],
              ),
        ),
        'assignBed': _i1.MethodConnector(
          name: 'assignBed',
          params: {
            'bedId': _i1.ParameterDescription(
              name: 'bedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).assignBed(
                session,
                params['bedId'],
                params['ticketId'],
                params['idempotencyKey'],
              ),
        ),
        'releaseBed': _i1.MethodConnector(
          name: 'releaseBed',
          params: {
            'bedId': _i1.ParameterDescription(
              name: 'bedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).releaseBed(
                session,
                params['bedId'],
                params['idempotencyKey'],
              ),
        ),
        'transferBed': _i1.MethodConnector(
          name: 'transferBed',
          params: {
            'fromBedId': _i1.ParameterDescription(
              name: 'fromBedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'toBedId': _i1.ParameterDescription(
              name: 'toBedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).transferBed(
                session,
                params['fromBedId'],
                params['toBedId'],
                params['idempotencyKey'],
              ),
        ),
        'markBedCleaned': _i1.MethodConnector(
          name: 'markBedCleaned',
          params: {
            'bedId': _i1.ParameterDescription(
              name: 'bedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).markBedCleaned(
                session,
                params['bedId'],
                params['idempotencyKey'],
              ),
        ),
        'setBedMaintenance': _i1.MethodConnector(
          name: 'setBedMaintenance',
          params: {
            'bedId': _i1.ParameterDescription(
              name: 'bedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'inMaintenance': _i1.ParameterDescription(
              name: 'inMaintenance',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['bed'] as _i5.BedEndpoint).setBedMaintenance(
                    session,
                    params['bedId'],
                    params['inMaintenance'],
                    params['idempotencyKey'],
                  ),
        ),
        'addToWaitlist': _i1.MethodConnector(
          name: 'addToWaitlist',
          params: {
            'wardId': _i1.ParameterDescription(
              name: 'wardId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).addToWaitlist(
                session,
                params['wardId'],
                params['ticketId'],
                params['idempotencyKey'],
              ),
        ),
        'removeFromWaitlist': _i1.MethodConnector(
          name: 'removeFromWaitlist',
          params: {
            'entryId': _i1.ParameterDescription(
              name: 'entryId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['bed'] as _i5.BedEndpoint).removeFromWaitlist(
                    session,
                    params['entryId'],
                    params['idempotencyKey'],
                  ),
        ),
        'reserveBed': _i1.MethodConnector(
          name: 'reserveBed',
          params: {
            'bedId': _i1.ParameterDescription(
              name: 'bedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['bed'] as _i5.BedEndpoint).reserveBed(
                session,
                params['bedId'],
                params['ticketId'],
                params['idempotencyKey'],
              ),
        ),
        'cancelReservation': _i1.MethodConnector(
          name: 'cancelReservation',
          params: {
            'bedId': _i1.ParameterDescription(
              name: 'bedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['bed'] as _i5.BedEndpoint).cancelReservation(
                    session,
                    params['bedId'],
                    params['idempotencyKey'],
                  ),
        ),
      },
    );
    connectors['discovery'] = _i1.EndpointConnector(
      name: 'discovery',
      endpoint: endpoints['discovery']!,
      methodConnectors: {
        'search': _i1.MethodConnector(
          name: 'search',
          params: {
            'query': _i1.ParameterDescription(
              name: 'query',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'category': _i1.ParameterDescription(
              name: 'category',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['discovery'] as _i6.DiscoveryEndpoint).search(
                    session,
                    params['query'],
                    params['category'],
                  ),
        ),
        'branchDetails': _i1.MethodConnector(
          name: 'branchDetails',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['discovery'] as _i6.DiscoveryEndpoint)
                  .branchDetails(
                    session,
                    params['branchId'],
                  ),
        ),
        'businessPage': _i1.MethodConnector(
          name: 'businessPage',
          params: {
            'slug': _i1.ParameterDescription(
              name: 'slug',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['discovery'] as _i6.DiscoveryEndpoint)
                  .businessPage(
                    session,
                    params['slug'],
                  ),
        ),
        'watchBranch': _i1.MethodStreamConnector(
          name: 'watchBranch',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) =>
                  (endpoints['discovery'] as _i6.DiscoveryEndpoint).watchBranch(
                    session,
                    params['branchId'],
                  ),
        ),
      },
    );
    connectors['guest'] = _i1.EndpointConnector(
      name: 'guest',
      endpoint: endpoints['guest']!,
      methodConnectors: {
        'join': _i1.MethodConnector(
          name: 'join',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'serviceId': _i1.ParameterDescription(
              name: 'serviceId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'phone': _i1.ParameterDescription(
              name: 'phone',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'preferredCounterId': _i1.ParameterDescription(
              name: 'preferredCounterId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['guest'] as _i7.GuestEndpoint).join(
                session,
                params['branchId'],
                params['serviceId'],
                params['name'],
                params['phone'],
                params['preferredCounterId'],
                params['idempotencyKey'],
              ),
        ),
        'position': _i1.MethodConnector(
          name: 'position',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'accessToken': _i1.ParameterDescription(
              name: 'accessToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['guest'] as _i7.GuestEndpoint).position(
                session,
                params['ticketId'],
                params['accessToken'],
              ),
        ),
        'cancel': _i1.MethodConnector(
          name: 'cancel',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'accessToken': _i1.ParameterDescription(
              name: 'accessToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['guest'] as _i7.GuestEndpoint).cancel(
                session,
                params['ticketId'],
                params['accessToken'],
                params['idempotencyKey'],
              ),
        ),
        'checkIn': _i1.MethodConnector(
          name: 'checkIn',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'accessToken': _i1.ParameterDescription(
              name: 'accessToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'code': _i1.ParameterDescription(
              name: 'code',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['guest'] as _i7.GuestEndpoint).checkIn(
                session,
                params['ticketId'],
                params['accessToken'],
                params['code'],
                params['idempotencyKey'],
              ),
        ),
        'pushBack': _i1.MethodConnector(
          name: 'pushBack',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'accessToken': _i1.ParameterDescription(
              name: 'accessToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['guest'] as _i7.GuestEndpoint).pushBack(
                session,
                params['ticketId'],
                params['accessToken'],
                params['idempotencyKey'],
              ),
        ),
        'reportIssue': _i1.MethodConnector(
          name: 'reportIssue',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'accessToken': _i1.ParameterDescription(
              name: 'accessToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'kind': _i1.ParameterDescription(
              name: 'kind',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'note': _i1.ParameterDescription(
              name: 'note',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['guest'] as _i7.GuestEndpoint).reportIssue(
                session,
                params['ticketId'],
                params['accessToken'],
                params['kind'],
                params['note'],
                params['idempotencyKey'],
              ),
        ),
        'displayBoard': _i1.MethodConnector(
          name: 'displayBoard',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'displayToken': _i1.ParameterDescription(
              name: 'displayToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['guest'] as _i7.GuestEndpoint).displayBoard(
                session,
                params['branchId'],
                params['displayToken'],
              ),
        ),
      },
    );
    connectors['phoneAuth'] = _i1.EndpointConnector(
      name: 'phoneAuth',
      endpoint: endpoints['phoneAuth']!,
      methodConnectors: {
        'requestCode': _i1.MethodConnector(
          name: 'requestCode',
          params: {
            'phone': _i1.ParameterDescription(
              name: 'phone',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['phoneAuth'] as _i8.PhoneAuthEndpoint).requestCode(
                    session,
                    params['phone'],
                  ),
        ),
        'verifyCode': _i1.MethodConnector(
          name: 'verifyCode',
          params: {
            'phone': _i1.ParameterDescription(
              name: 'phone',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'code': _i1.ParameterDescription(
              name: 'code',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['phoneAuth'] as _i8.PhoneAuthEndpoint).verifyCode(
                    session,
                    params['phone'],
                    params['code'],
                  ),
        ),
      },
    );
    connectors['queue'] = _i1.EndpointConnector(
      name: 'queue',
      endpoint: endpoints['queue']!,
      methodConnectors: {
        'joinQueue': _i1.MethodConnector(
          name: 'joinQueue',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'serviceId': _i1.ParameterDescription(
              name: 'serviceId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'preferredCounterId': _i1.ParameterDescription(
              name: 'preferredCounterId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).joinQueue(
                session,
                params['branchId'],
                params['serviceId'],
                params['preferredCounterId'],
                params['idempotencyKey'],
              ),
        ),
        'cancel': _i1.MethodConnector(
          name: 'cancel',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).cancel(
                session,
                params['ticketId'],
                params['idempotencyKey'],
              ),
        ),
        'myActiveTickets': _i1.MethodConnector(
          name: 'myActiveTickets',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint)
                  .myActiveTickets(session),
        ),
        'myHistory': _i1.MethodConnector(
          name: 'myHistory',
          params: {
            'limit': _i1.ParameterDescription(
              name: 'limit',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).myHistory(
                session,
                params['limit'],
              ),
        ),
        'position': _i1.MethodConnector(
          name: 'position',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).position(
                session,
                params['ticketId'],
              ),
        ),
        'checkIn': _i1.MethodConnector(
          name: 'checkIn',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'code': _i1.ParameterDescription(
              name: 'code',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).checkIn(
                session,
                params['ticketId'],
                params['code'],
                params['idempotencyKey'],
              ),
        ),
        'flagUrgent': _i1.MethodConnector(
          name: 'flagUrgent',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).flagUrgent(
                session,
                params['ticketId'],
                params['idempotencyKey'],
              ),
        ),
        'pushBack': _i1.MethodConnector(
          name: 'pushBack',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).pushBack(
                session,
                params['ticketId'],
                params['idempotencyKey'],
              ),
        ),
        'reportIssue': _i1.MethodConnector(
          name: 'reportIssue',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'kind': _i1.ParameterDescription(
              name: 'kind',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'note': _i1.ParameterDescription(
              name: 'note',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).reportIssue(
                session,
                params['ticketId'],
                params['kind'],
                params['note'],
                params['idempotencyKey'],
              ),
        ),
        'slots': _i1.MethodConnector(
          name: 'slots',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'serviceId': _i1.ParameterDescription(
              name: 'serviceId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'date': _i1.ParameterDescription(
              name: 'date',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).slots(
                session,
                params['branchId'],
                params['serviceId'],
                params['date'],
              ),
        ),
        'bookAppointment': _i1.MethodConnector(
          name: 'bookAppointment',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'serviceId': _i1.ParameterDescription(
              name: 'serviceId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'slotStart': _i1.ParameterDescription(
              name: 'slotStart',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['queue'] as _i9.QueueEndpoint).bookAppointment(
                    session,
                    params['branchId'],
                    params['serviceId'],
                    params['slotStart'],
                    params['idempotencyKey'],
                  ),
        ),
        'reschedule': _i1.MethodConnector(
          name: 'reschedule',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'slotStart': _i1.ParameterDescription(
              name: 'slotStart',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).reschedule(
                session,
                params['ticketId'],
                params['slotStart'],
                params['idempotencyKey'],
              ),
        ),
        'savedPlaces': _i1.MethodConnector(
          name: 'savedPlaces',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).savedPlaces(
                session,
              ),
        ),
        'setSaved': _i1.MethodConnector(
          name: 'setSaved',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'saved': _i1.ParameterDescription(
              name: 'saved',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['queue'] as _i9.QueueEndpoint).setSaved(
                session,
                params['branchId'],
                params['saved'],
              ),
        ),
      },
    );
    connectors['report'] = _i1.EndpointConnector(
      name: 'report',
      endpoint: endpoints['report']!,
      methodConnectors: {
        'reportData': _i1.MethodConnector(
          name: 'reportData',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'from': _i1.ParameterDescription(
              name: 'from',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
            'to': _i1.ParameterDescription(
              name: 'to',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['report'] as _i10.ReportEndpoint).reportData(
                    session,
                    params['branchId'],
                    params['from'],
                    params['to'],
                  ),
        ),
        'customerReports': _i1.MethodConnector(
          name: 'customerReports',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'from': _i1.ParameterDescription(
              name: 'from',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
            'to': _i1.ParameterDescription(
              name: 'to',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['report'] as _i10.ReportEndpoint).customerReports(
                    session,
                    params['branchId'],
                    params['from'],
                    params['to'],
                  ),
        ),
      },
    );
    connectors['setup'] = _i1.EndpointConnector(
      name: 'setup',
      endpoint: endpoints['setup']!,
      methodConnectors: {
        'registerBusiness': _i1.MethodConnector(
          name: 'registerBusiness',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'type': _i1.ParameterDescription(
              name: 'type',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'branchName': _i1.ParameterDescription(
              name: 'branchName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'address': _i1.ParameterDescription(
              name: 'address',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'lat': _i1.ParameterDescription(
              name: 'lat',
              type: _i1.getType<double?>(),
              nullable: true,
            ),
            'lng': _i1.ParameterDescription(
              name: 'lng',
              type: _i1.getType<double?>(),
              nullable: true,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['setup'] as _i11.SetupEndpoint).registerBusiness(
                    session,
                    params['name'],
                    params['type'],
                    params['branchName'],
                    params['address'],
                    params['lat'],
                    params['lng'],
                    params['idempotencyKey'],
                  ),
        ),
        'saveBranchLocation': _i1.MethodConnector(
          name: 'saveBranchLocation',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'address': _i1.ParameterDescription(
              name: 'address',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'lat': _i1.ParameterDescription(
              name: 'lat',
              type: _i1.getType<double?>(),
              nullable: true,
            ),
            'lng': _i1.ParameterDescription(
              name: 'lng',
              type: _i1.getType<double?>(),
              nullable: true,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['setup'] as _i11.SetupEndpoint).saveBranchLocation(
                    session,
                    params['branchId'],
                    params['address'],
                    params['lat'],
                    params['lng'],
                    params['idempotencyKey'],
                  ),
        ),
        'myAdminBusinesses': _i1.MethodConnector(
          name: 'myAdminBusinesses',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint)
                  .myAdminBusinesses(session),
        ),
        'branchesOf': _i1.MethodConnector(
          name: 'branchesOf',
          params: {
            'businessId': _i1.ParameterDescription(
              name: 'businessId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).branchesOf(
                session,
                params['businessId'],
              ),
        ),
        'servicesOf': _i1.MethodConnector(
          name: 'servicesOf',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).servicesOf(
                session,
                params['branchId'],
              ),
        ),
        'saveService': _i1.MethodConnector(
          name: 'saveService',
          params: {
            'service': _i1.ParameterDescription(
              name: 'service',
              type: _i1.getType<_i13.Service>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).saveService(
                session,
                params['service'],
                params['idempotencyKey'],
              ),
        ),
        'countersOf': _i1.MethodConnector(
          name: 'countersOf',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).countersOf(
                session,
                params['branchId'],
              ),
        ),
        'saveCounter': _i1.MethodConnector(
          name: 'saveCounter',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'kind': _i1.ParameterDescription(
              name: 'kind',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'serviceIds': _i1.ParameterDescription(
              name: 'serviceIds',
              type: _i1.getType<List<int>>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).saveCounter(
                session,
                params['id'],
                params['branchId'],
                params['name'],
                params['kind'],
                params['serviceIds'],
                params['idempotencyKey'],
              ),
        ),
        'scheduleOf': _i1.MethodConnector(
          name: 'scheduleOf',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).scheduleOf(
                session,
                params['branchId'],
              ),
        ),
        'saveSchedule': _i1.MethodConnector(
          name: 'saveSchedule',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'scheduleJson': _i1.ParameterDescription(
              name: 'scheduleJson',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['setup'] as _i11.SetupEndpoint).saveSchedule(
                    session,
                    params['branchId'],
                    params['scheduleJson'],
                    params['idempotencyKey'],
                  ),
        ),
        'saveBranchSettings': _i1.MethodConnector(
          name: 'saveBranchSettings',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'requireCheckIn': _i1.ParameterDescription(
              name: 'requireCheckIn',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'noShowMinutes': _i1.ParameterDescription(
              name: 'noShowMinutes',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'customerChoosesStaff': _i1.ParameterDescription(
              name: 'customerChoosesStaff',
              type: _i1.getType<bool?>(),
              nullable: true,
            ),
            'assignmentMode': _i1.ParameterDescription(
              name: 'assignmentMode',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'notifyChannel': _i1.ParameterDescription(
              name: 'notifyChannel',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'nearTurnAt': _i1.ParameterDescription(
              name: 'nearTurnAt',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['setup'] as _i11.SetupEndpoint).saveBranchSettings(
                    session,
                    params['branchId'],
                    params['requireCheckIn'],
                    params['noShowMinutes'],
                    params['customerChoosesStaff'],
                    params['assignmentMode'],
                    params['notifyChannel'],
                    params['nearTurnAt'],
                    params['idempotencyKey'],
                  ),
        ),
        'messageLog': _i1.MethodConnector(
          name: 'messageLog',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'from': _i1.ParameterDescription(
              name: 'from',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
            'to': _i1.ParameterDescription(
              name: 'to',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).messageLog(
                session,
                params['branchId'],
                params['from'],
                params['to'],
              ),
        ),
        'savePublicProfile': _i1.MethodConnector(
          name: 'savePublicProfile',
          params: {
            'businessId': _i1.ParameterDescription(
              name: 'businessId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'slug': _i1.ParameterDescription(
              name: 'slug',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'listedInDiscovery': _i1.ParameterDescription(
              name: 'listedInDiscovery',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['setup'] as _i11.SetupEndpoint).savePublicProfile(
                    session,
                    params['businessId'],
                    params['slug'],
                    params['listedInDiscovery'],
                    params['idempotencyKey'],
                  ),
        ),
        'displayToken': _i1.MethodConnector(
          name: 'displayToken',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['setup'] as _i11.SetupEndpoint).displayToken(
                    session,
                    params['branchId'],
                  ),
        ),
        'rotateDisplayToken': _i1.MethodConnector(
          name: 'rotateDisplayToken',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['setup'] as _i11.SetupEndpoint).rotateDisplayToken(
                    session,
                    params['branchId'],
                    params['idempotencyKey'],
                  ),
        ),
        'staffOf': _i1.MethodConnector(
          name: 'staffOf',
          params: {
            'businessId': _i1.ParameterDescription(
              name: 'businessId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).staffOf(
                session,
                params['businessId'],
              ),
        ),
        'inviteStaff': _i1.MethodConnector(
          name: 'inviteStaff',
          params: {
            'businessId': _i1.ParameterDescription(
              name: 'businessId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'phone': _i1.ParameterDescription(
              name: 'phone',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'role': _i1.ParameterDescription(
              name: 'role',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'canManageBeds': _i1.ParameterDescription(
              name: 'canManageBeds',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).inviteStaff(
                session,
                params['businessId'],
                params['phone'],
                params['role'],
                params['branchId'],
                params['canManageBeds'],
                params['idempotencyKey'],
              ),
        ),
        'removeStaff': _i1.MethodConnector(
          name: 'removeStaff',
          params: {
            'businessId': _i1.ParameterDescription(
              name: 'businessId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'phone': _i1.ParameterDescription(
              name: 'phone',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['setup'] as _i11.SetupEndpoint).removeStaff(
                session,
                params['businessId'],
                params['phone'],
                params['idempotencyKey'],
              ),
        ),
      },
    );
    connectors['staffQueue'] = _i1.EndpointConnector(
      name: 'staffQueue',
      endpoint: endpoints['staffQueue']!,
      methodConnectors: {
        'myBranches': _i1.MethodConnector(
          name: 'myBranches',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffQueue'] as _i12.StaffQueueEndpoint)
                  .myBranches(session),
        ),
        'services': _i1.MethodConnector(
          name: 'services',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffQueue'] as _i12.StaffQueueEndpoint).services(
                    session,
                    params['branchId'],
                  ),
        ),
        'counters': _i1.MethodConnector(
          name: 'counters',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffQueue'] as _i12.StaffQueueEndpoint).counters(
                    session,
                    params['branchId'],
                  ),
        ),
        'counterToday': _i1.MethodConnector(
          name: 'counterToday',
          params: {
            'counterId': _i1.ParameterDescription(
              name: 'counterId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffQueue'] as _i12.StaffQueueEndpoint)
                  .counterToday(
                    session,
                    params['counterId'],
                  ),
        ),
        'board': _i1.MethodConnector(
          name: 'board',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffQueue'] as _i12.StaffQueueEndpoint).board(
                    session,
                    params['branchId'],
                  ),
        ),
        'setCounterStatus': _i1.MethodConnector(
          name: 'setCounterStatus',
          params: {
            'counterId': _i1.ParameterDescription(
              name: 'counterId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'status': _i1.ParameterDescription(
              name: 'status',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffQueue'] as _i12.StaffQueueEndpoint)
                  .setCounterStatus(
                    session,
                    params['counterId'],
                    params['status'],
                    params['idempotencyKey'],
                  ),
        ),
        'callNext': _i1.MethodConnector(
          name: 'callNext',
          params: {
            'counterId': _i1.ParameterDescription(
              name: 'counterId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffQueue'] as _i12.StaffQueueEndpoint).callNext(
                    session,
                    params['counterId'],
                    params['idempotencyKey'],
                  ),
        ),
        'callTicket': _i1.MethodConnector(
          name: 'callTicket',
          params: {
            'counterId': _i1.ParameterDescription(
              name: 'counterId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffQueue'] as _i12.StaffQueueEndpoint)
                  .callTicket(
                    session,
                    params['counterId'],
                    params['ticketId'],
                    params['idempotencyKey'],
                  ),
        ),
        'act': _i1.MethodConnector(
          name: 'act',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'action': _i1.ParameterDescription(
              name: 'action',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffQueue'] as _i12.StaffQueueEndpoint).act(
                    session,
                    params['ticketId'],
                    params['action'],
                    params['idempotencyKey'],
                  ),
        ),
        'transfer': _i1.MethodConnector(
          name: 'transfer',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'toServiceId': _i1.ParameterDescription(
              name: 'toServiceId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffQueue'] as _i12.StaffQueueEndpoint).transfer(
                    session,
                    params['ticketId'],
                    params['toServiceId'],
                    params['idempotencyKey'],
                  ),
        ),
        'addWalkIn': _i1.MethodConnector(
          name: 'addWalkIn',
          params: {
            'branchId': _i1.ParameterDescription(
              name: 'branchId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'serviceId': _i1.ParameterDescription(
              name: 'serviceId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'phone': _i1.ParameterDescription(
              name: 'phone',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'preferredCounterId': _i1.ParameterDescription(
              name: 'preferredCounterId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffQueue'] as _i12.StaffQueueEndpoint)
                  .addWalkIn(
                    session,
                    params['branchId'],
                    params['serviceId'],
                    params['name'],
                    params['phone'],
                    params['preferredCounterId'],
                    params['idempotencyKey'],
                  ),
        ),
        'setPriority': _i1.MethodConnector(
          name: 'setPriority',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'level': _i1.ParameterDescription(
              name: 'level',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'idempotencyKey': _i1.ParameterDescription(
              name: 'idempotencyKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffQueue'] as _i12.StaffQueueEndpoint)
                  .setPriority(
                    session,
                    params['ticketId'],
                    params['level'],
                    params['idempotencyKey'],
                  ),
        ),
      },
    );
    modules['serverpod_auth_core'] = _i14.Endpoints()
      ..initializeEndpoints(server);
  }
}
