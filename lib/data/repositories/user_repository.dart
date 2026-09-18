import 'dart:developer';

import 'package:dio/dio.dart';

import '../../core/network/api_config.dart';
import '../models/app_user.dart';
import '../models/paged_result.dart';
import '../models/picked_image.dart';

/// Data-source contract for users. Swap [InMemoryUserRepository] for a REST or
/// Firestore implementation later without touching the ViewModel or View.
abstract class UserRepository {
  Future<PagedResult<AppUser>> getUsers({int page = 1, int limit = 20});

  /// Persists a brand-new user (assigning its id) and returns the stored copy.
  Future<AppUser> addUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  });

  /// Persists an edited user and returns the stored copy. Only pass an image
  /// that was actually changed — `null` means "leave it as is".
  Future<AppUser> updateUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  });
}

/// Fake repository backed by a mutable seed list and an artificial delay, so the
/// UI's loading / empty / error states are all reachable during development.
class InMemoryUserRepository implements UserRepository {
  final List<AppUser> _users = List<AppUser>.of(_seed);

  @override
  Future<PagedResult<AppUser>> getUsers({int page = 1, int limit = 20}) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return PagedResult(
      items: List<AppUser>.unmodifiable(_users),
      page: 1,
      totalPages: 1,
      totalRecords: _users.length,
    );
  }

  @override
  Future<AppUser> addUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    log('Adding user: ${user.toJson()}, photo: ${photo?.filename}, '
        'logo: ${logo?.filename}, coverImage: ${coverImage?.filename}');
    final created = user.copyWith(
      id: 'u${DateTime.now().millisecondsSinceEpoch}',
    );
    _users.insert(0, created);
    return created;
  }

  @override
  Future<AppUser> updateUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index == -1) {
      throw Exception('User "${user.id}" no longer exists.');
    }
    _users[index] = user;
    return user;
  }

  static final List<AppUser> _seed = [
    AppUser(
      id: 'u1',
      name: 'Kiran Malve',
      email: 'kiran@ankshastry.com',
      role: UserRole.admin,
      isActive: true,
      joinedOn: DateTime(2023, 2, 11),
    ),
    AppUser(
      id: 'u2',
      name: 'Ananya Deshpande',
      email: 'ananya.d@ankshastry.com',
      role: UserRole.astrologer,
      isActive: true,
      joinedOn: DateTime(2023, 6, 4),
    ),
    AppUser(
      id: 'u3',
      name: 'Rohan Iyer',
      email: 'rohan.iyer@ankshastry.com',
      role: UserRole.astrologer,
      isActive: true,
      joinedOn: DateTime(2024, 1, 19),
    ),
    AppUser(
      id: 'u4',
      name: 'Meera Nair',
      email: 'meera.nair@ankshastry.com',
      role: UserRole.staff,
      isActive: false,
      joinedOn: DateTime(2024, 3, 28),
    ),
    AppUser(
      id: 'u5',
      name: 'Sahil Kapoor',
      email: 'sahil.k@gmail.com',
      role: UserRole.member,
      isActive: true,
      joinedOn: DateTime(2024, 8, 2),
    ),
    AppUser(
      id: 'u6',
      name: 'Priya Sharma',
      email: 'priya.sharma@gmail.com',
      role: UserRole.member,
      isActive: true,
      joinedOn: DateTime(2025, 1, 15),
    ),
    AppUser(
      id: 'u7',
      name: 'Vikram Rao',
      email: 'vikram.rao@outlook.com',
      role: UserRole.member,
      isActive: false,
      joinedOn: DateTime(2025, 4, 9),
    ),
    AppUser(
      id: 'u8',
      name: 'Fatima Sheikh',
      email: 'fatima.sheikh@gmail.com',
      role: UserRole.member,
      isActive: true,
      joinedOn: DateTime(2025, 7, 21),
    ),
  ];
}

/// Talks to `/users/list`, `/users/createUser` and `/users/updateUser` with
/// Dio.
class ApiUserRepository implements UserRepository {
  ApiUserRepository({required this.dio});

  final Dio dio;

  @override
  Future<PagedResult<AppUser>> getUsers({int page = 1, int limit = 20}) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.usersList,
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = response.data ?? const {};
      final rows = (body['data'] as List?) ?? const [];

      final items = rows
          .cast<Map<String, dynamic>>()
          .map(AppUser.fromApiJson)
          .toList();

      return PagedResult.fromApiBody(
        body: body,
        items: items,
        requestedPage: page,
        requestedLimit: limit,
      );
    } on DioException catch (e) {
      throw Exception(_messageFor(e));
    }
  }

  @override
  Future<AppUser> addUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) =>
      _submit(
        user,
        ApiConfig.createUser,
        photo: photo,
        logo: logo,
        coverImage: coverImage,
      );

  @override
  Future<AppUser> updateUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) =>
      _submit(
        user,
        ApiConfig.updateUser,
        photo: photo,
        logo: logo,
        coverImage: coverImage,
      );

  /// Shared by create/update — both endpoints take the same form fields.
  ///
  /// The field *keys* here must be real database column names, not the
  /// human-readable labels from the API spec ("Contact No", "Company ID",
  /// ...): the backend appears to drop them straight into a raw
  /// `INSERT INTO users (...)` column list, so a label with a space in it
  /// breaks the SQL. These keys instead match what `/users/list` already
  /// returns for the same columns (`contactNo`, `company_id`, `blood_group`,
  /// `Expertise`, `about_us`, `google_location`, `time_zone`, `dateOfBirth`,
  /// `show_on_website`, `status`, and — for the images — `photo`, `logo`,
  /// `profile_cover_img`).
  ///
  /// An image is only attached when non-null, so an update that didn't touch
  /// a given picker sends nothing for it, matching "only send updated image
  /// fields" from the API spec.
  Future<AppUser> _submit(
    AppUser user,
    String path, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async {
    final fields = {
      // Required for updateUser to know which row to update; harmless to
      // omit on create, since there's no id yet at that point.
      if (user.id.isNotEmpty) 'id': user.id,
      'name': user.name,
      'userName': user.username ?? '',
      'email': user.email,
      'contactNo': user.mobileNumber ?? '',
      'company_id': user.companyId?.toString() ?? '',
      'roleID': user.roleId?.toString() ?? '',
      'is_approver': user.approvalPrivileges ? 'Yes' : 'No',
      'show_on_website': user.showOnWebsite ? 'Yes' : 'No',
      'status': user.isActive ? 'Active' : 'Inactive',
      'whatsappNo': user.whatsappNumber ?? '',
      'blood_group': user.bloodGroup ?? '',
      'awards': user.awards ?? '',
      'Expertise': user.expertise ?? '',
      'about_us': user.aboutUs ?? '',
      'google_location': user.googleLocation ?? '',
      'time_zone': user.timeZone ?? '',
      'dateOfBirth': user.dateOfBirth == null
          ? ''
          : _formatDate(user.dateOfBirth!),
    };
    log('$path request fields: $fields, photo: ${photo?.filename}, '
        'logo: ${logo?.filename}, coverImage: ${coverImage?.filename}');

    try {
      final formData = FormData.fromMap(fields);
      if (photo != null) {
        formData.files.add(
          MapEntry(
            'photo',
            MultipartFile.fromBytes(photo.bytes, filename: photo.filename),
          ),
        );
      }
      if (logo != null) {
        formData.files.add(
          MapEntry(
            'logo',
            MultipartFile.fromBytes(logo.bytes, filename: logo.filename),
          ),
        );
      }
      if (coverImage != null) {
        formData.files.add(
          MapEntry(
            'profile_cover_img',
            MultipartFile.fromBytes(
              coverImage.bytes,
              filename: coverImage.filename,
            ),
          ),
        );
      }

      final response = await dio.post<Map<String, dynamic>>(
        path,
        data: formData,
      );
      final body = response.data ?? const {};
      log('$path response body: $body');
      if (body['success'] != true) {
        throw Exception(
          body['message'] as String? ?? 'Could not save the user.',
        );
      }

      final insertId = body['insertId'];
      return user.copyWith(id: insertId != null ? '$insertId' : user.id);
    } on DioException catch (e) {
      log('$path error response body: ${e.response?.data}');
      throw Exception(_messageFor(e, action: 'save the user'));
    }
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _messageFor(DioException e, {String action = 'load users'}) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The server took too long to respond. Try again.';
      case DioExceptionType.connectionError:
        return 'Could not reach the server. Check your connection.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final serverMsg = (e.response?.data is Map)
            ? (e.response!.data['message'] as String?)
            : null;
        return serverMsg ?? 'Could not $action (error $code).';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
