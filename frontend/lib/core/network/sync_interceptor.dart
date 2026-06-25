import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/storage/local_database.dart';
import 'package:home_finance_manager/core/storage/secure_storage.dart';

class SyncInterceptor extends Interceptor {
  final LocalDatabase _localDb = LocalDatabase.instance;
  bool _isSyncing = false;

  Future<bool> _isOffline() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult.contains(ConnectivityResult.none);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (await _isOffline()) {
      debugPrint('[SyncInterceptor] Offline detected. Mocking request: ${options.method} ${options.path}');
      try {
        final mockResponse = await _handleOfflineRequest(options);
        return handler.resolve(mockResponse);
      } catch (e) {
        debugPrint('[SyncInterceptor] Failed to mock request: $e');
        return handler.reject(
          DioException(
            requestOptions: options,
            error: 'Offline mode error: $e',
            type: DioExceptionType.connectionError,
          ),
        );
      }
    }

    // Auto-trigger sync in background when online
    _triggerSync();

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    // Only cache successful standard JSON requests
    if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
      await _cacheOnlineResponse(response);
    }
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Fallback to local cache if network call fails due to connection issues
    final isNetworkError = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout;

    if (isNetworkError) {
      debugPrint('[SyncInterceptor] Connection error. Falling back to local database: ${err.requestOptions.method} ${err.requestOptions.path}');
      try {
        final mockResponse = await _handleOfflineRequest(err.requestOptions);
        return handler.resolve(mockResponse);
      } catch (e) {
        debugPrint('[SyncInterceptor] Fallback failed: $e');
      }
    }
    return handler.next(err);
  }

  // --- Offline Handler ---
  Future<Response> _handleOfflineRequest(RequestOptions options) async {
    final path = options.path;
    final method = options.method;
    final queryParams = options.queryParameters;
    final body = options.data is Map ? options.data as Map<String, dynamic> : null;

    if (method == 'GET') {
      if (path.endsWith(ApiEndpoints.categories)) {
        final rows = await _localDb.query('categories');
        return _mockSuccess(rows);
      }

      if (path.endsWith(ApiEndpoints.expenses)) {
        final categoryRows = await _localDb.query('categories');
        final categoryMap = {for (var c in categoryRows) c['id'] as int: c};
        final expenseRows = await _localDb.query('expenses', orderBy: 'tanggal DESC');

        var data = expenseRows.map((row) {
          final categoryId = row['category_id'] as int?;
          final category = categoryMap[categoryId];
          final mutableRow = Map<String, dynamic>.from(row);
          mutableRow['category'] = category;
          return mutableRow;
        }).toList();

        // Apply filters
        if (queryParams['category_id'] != null) {
          final catId = int.tryParse(queryParams['category_id'].toString());
          data = data.where((item) => item['category_id'] == catId).toList();
        }
        if (queryParams['start_date'] != null) {
          final startDate = DateTime.parse(queryParams['start_date'].toString());
          data = data.where((item) => DateTime.parse(item['tanggal'].toString()).isAfter(startDate.subtract(const Duration(days: 1)))).toList();
        }
        if (queryParams['end_date'] != null) {
          final endDate = DateTime.parse(queryParams['end_date'].toString());
          data = data.where((item) => DateTime.parse(item['tanggal'].toString()).isBefore(endDate.add(const Duration(days: 1)))).toList();
        }

        final total = data.length;

        // Apply pagination
        final page = int.tryParse(queryParams['page']?.toString() ?? '1') ?? 1;
        final limit = int.tryParse(queryParams['limit']?.toString() ?? '10') ?? 10;
        final offset = (page - 1) * limit;

        if (offset < data.length) {
          data = data.skip(offset).take(limit).toList();
        } else {
          data = [];
        }

        return _mockSuccess(data, extra: {'total': total});
      }

      if (path.endsWith(ApiEndpoints.incomes)) {
        final categoryRows = await _localDb.query('categories');
        final categoryMap = {for (var c in categoryRows) c['id'] as int: c};
        final incomeRows = await _localDb.query('incomes', orderBy: 'tanggal DESC');

        var data = incomeRows.map((row) {
          final categoryId = row['category_id'] as int?;
          final category = categoryMap[categoryId];
          final mutableRow = Map<String, dynamic>.from(row);
          mutableRow['category'] = category;
          return mutableRow;
        }).toList();

        // Apply filters
        if (queryParams['category_id'] != null) {
          final catId = int.tryParse(queryParams['category_id'].toString());
          data = data.where((item) => item['category_id'] == catId).toList();
        }
        if (queryParams['start_date'] != null) {
          final startDate = DateTime.parse(queryParams['start_date'].toString());
          data = data.where((item) => DateTime.parse(item['tanggal'].toString()).isAfter(startDate.subtract(const Duration(days: 1)))).toList();
        }
        if (queryParams['end_date'] != null) {
          final endDate = DateTime.parse(queryParams['end_date'].toString());
          data = data.where((item) => DateTime.parse(item['tanggal'].toString()).isBefore(endDate.add(const Duration(days: 1)))).toList();
        }

        final total = data.length;

        // Apply pagination
        final page = int.tryParse(queryParams['page']?.toString() ?? '1') ?? 1;
        final limit = int.tryParse(queryParams['limit']?.toString() ?? '10') ?? 10;
        final offset = (page - 1) * limit;

        if (offset < data.length) {
          data = data.skip(offset).take(limit).toList();
        } else {
          data = [];
        }

        return _mockSuccess(data, extra: {'total': total});
      }

      if (path.contains(ApiEndpoints.budgets)) {
        final month = int.tryParse(queryParams['month']?.toString() ?? DateTime.now().month.toString()) ?? DateTime.now().month;
        final year = int.tryParse(queryParams['year']?.toString() ?? DateTime.now().year.toString()) ?? DateTime.now().year;

        final categoryRows = await _localDb.query('categories');
        final categoryMap = {for (var c in categoryRows) c['id'] as int: c};

        if (path.endsWith(ApiEndpoints.budgetProgress)) {
          final budgetRows = await _localDb.query('budgets', where: 'bulan = ? AND tahun = ?', whereArgs: [month, year]);
          final progressList = [];

          for (var b in budgetRows) {
            final catId = b['category_id'] as int;
            final category = categoryMap[catId];
            final limit = (b['nominal'] as num).toDouble();

            // Calculate total spent locally in this category/month/year
            final expRows = await _localDb.query('expenses', where: 'category_id = ?', whereArgs: [catId]);
            double spent = 0;
            for (var exp in expRows) {
              final tanggalStr = exp['tanggal'] as String;
              final date = DateTime.parse(tanggalStr);
              if (date.month == month && date.year == year) {
                spent += (exp['nominal'] as num).toDouble();
              }
            }

            progressList.add({
              'category_id': catId,
              'category': category,
              'limit': limit,
              'spent': spent,
              'remaining': limit - spent,
              'progress': limit > 0 ? (spent / limit * 100) : 0.0,
            });
          }

          return _mockSuccess(progressList);
        } else {
          final budgetRows = await _localDb.query('budgets', where: 'bulan = ? AND tahun = ?', whereArgs: [month, year]);
          final data = budgetRows.map((row) {
            final categoryId = row['category_id'] as int?;
            final category = categoryMap[categoryId];
            final mutableRow = Map<String, dynamic>.from(row);
            mutableRow['category'] = category;
            return mutableRow;
          }).toList();
          return _mockSuccess(data);
        }
      }

      if (path.endsWith(ApiEndpoints.savings)) {
        final rows = await _localDb.query('savings');
        return _mockSuccess(rows);
      }

      if (path.endsWith(ApiEndpoints.dashboard)) {
        final cache = await _localDb.query('api_cache', where: 'url = ?', whereArgs: [ApiEndpoints.dashboard]);
        if (cache.isNotEmpty) {
          final jsonStr = cache.first['response'] as String;
          final dashboardData = jsonDecode(jsonStr)['data'] as Map<String, dynamic>;
          final patchedData = await _patchDashboardOffline(dashboardData);
          return _mockSuccess(patchedData);
        } else {
          // Empty state default dashboard
          return _mockSuccess({
            'total_saldo': 0.0,
            'total_pemasukan': 0.0,
            'total_pengeluaran': 0.0,
            'budget_bulan': 0.0,
            'sisa_budget': 0.0,
            'grafik_bulanan': [],
            'grafik_harian': [],
            'statistik_pengeluaran': [],
            'ringkasan_transaksi': []
          });
        }
      }

      if (path.endsWith(ApiEndpoints.reports)) {
        final cache = await _localDb.query('api_cache', where: 'url = ?', whereArgs: [ApiEndpoints.reports]);
        if (cache.isNotEmpty) {
          return _mockSuccess(jsonDecode(cache.first['response'] as String)['data']);
        }
        return _mockSuccess({'total_income': 0.0, 'total_expense': 0.0, 'net_savings': 0.0, 'breakdown': []});
      }
    }

    if (method == 'POST') {
      final tableName = _getTableNameFromPath(path);
      if (tableName != null && body != null) {
        final tempId = await _localDb.generateTempId(tableName);
        final mutableBody = Map<String, dynamic>.from(body);
        mutableBody['id'] = tempId;
        mutableBody['created_at'] = DateTime.now().toIso8601String();
        mutableBody['updated_at'] = DateTime.now().toIso8601String();

        await _localDb.insert(tableName, mutableBody);
        await _localDb.queueAction(
          endpoint: path,
          method: 'POST',
          body: body,
          tableName: tableName,
          localId: tempId,
        );

        return _mockSuccess(mutableBody, statusCode: 201);
      }
    }

    if (method == 'PUT') {
      final tableName = _getTableNameFromPath(path);
      final id = _getIdFromPath(path);
      if (tableName != null && id != null && body != null) {
        final mutableBody = Map<String, dynamic>.from(body);
        mutableBody['id'] = id;
        mutableBody['updated_at'] = DateTime.now().toIso8601String();

        await _localDb.update(tableName, mutableBody, where: 'id = ?', whereArgs: [id]);
        await _localDb.queueAction(
          endpoint: path,
          method: 'PUT',
          body: body,
          tableName: tableName,
          localId: id,
        );

        return _mockSuccess(mutableBody);
      }
    }

    if (method == 'DELETE') {
      final tableName = _getTableNameFromPath(path);
      final id = _getIdFromPath(path);
      if (tableName != null && id != null) {
        await _localDb.delete(tableName, where: 'id = ?', whereArgs: [id]);
        await _localDb.queueAction(
          endpoint: path,
          method: 'DELETE',
          tableName: tableName,
          localId: id,
        );
        return _mockSuccess(null, message: 'Deleted successfully');
      }
    }

    throw Exception('Offline path/method unsupported');
  }

  // --- Online Cache Writer ---
  Future<void> _cacheOnlineResponse(Response response) async {
    final path = response.requestOptions.path;
    final data = response.data;
    if (data == null || data['success'] != true) return;

    final payload = data['data'];

    // Categories Cache
    if (path.endsWith(ApiEndpoints.categories) && payload is List) {
      await _localDb.delete('categories');
      for (var item in payload) {
        if (item is Map<String, dynamic>) {
          await _localDb.insert('categories', _cleanDateTimeFields(item));
        }
      }
    }

    // Expenses Cache (only replace/upsert incoming data page-by-page)
    if (path.endsWith(ApiEndpoints.expenses)) {
      final items = payload is List ? payload : (payload['data'] is List ? payload['data'] : null);
      if (items != null) {
        for (var item in items) {
          if (item is Map<String, dynamic>) {
            final cleanItem = Map<String, dynamic>.from(item);
            if (cleanItem['category'] is Map) {
              await _localDb.insert('categories', _cleanDateTimeFields(Map<String, dynamic>.from(cleanItem['category'])));
              cleanItem['category_id'] = cleanItem['category']['id'];
            }
            cleanItem.remove('category');
            await _localDb.insert('expenses', _cleanDateTimeFields(cleanItem));
          }
        }
      }
    }

    // Incomes Cache
    if (path.endsWith(ApiEndpoints.incomes)) {
      final items = payload is List ? payload : (payload['data'] is List ? payload['data'] : null);
      if (items != null) {
        for (var item in items) {
          if (item is Map<String, dynamic>) {
            final cleanItem = Map<String, dynamic>.from(item);
            if (cleanItem['category'] is Map) {
              await _localDb.insert('categories', _cleanDateTimeFields(Map<String, dynamic>.from(cleanItem['category'])));
              cleanItem['category_id'] = cleanItem['category']['id'];
            }
            cleanItem.remove('category');
            await _localDb.insert('incomes', _cleanDateTimeFields(cleanItem));
          }
        }
      }
    }

    // Budgets Cache
    if (path.contains(ApiEndpoints.budgets) && !path.contains(ApiEndpoints.budgetProgress) && payload is List) {
      for (var item in payload) {
        if (item is Map<String, dynamic>) {
          final cleanItem = Map<String, dynamic>.from(item);
          if (cleanItem['category'] is Map) {
            await _localDb.insert('categories', _cleanDateTimeFields(Map<String, dynamic>.from(cleanItem['category'])));
            cleanItem['category_id'] = cleanItem['category']['id'];
          }
          cleanItem.remove('category');
          await _localDb.insert('budgets', _cleanDateTimeFields(cleanItem));
        }
      }
    }

    // Savings Cache
    if (path.endsWith(ApiEndpoints.savings) && payload is List) {
      await _localDb.delete('savings');
      for (var item in payload) {
        if (item is Map<String, dynamic>) {
          await _localDb.insert('savings', _cleanDateTimeFields(item));
        }
      }
    }

    // Dashboard Cache (save full JSON response string)
    if (path.endsWith(ApiEndpoints.dashboard)) {
      await _localDb.insert('api_cache', {
        'url': ApiEndpoints.dashboard,
        'response': jsonEncode(data),
        'updated_at': DateTime.now().toIso8601String()
      });
    }

    // Reports Cache
    if (path.endsWith(ApiEndpoints.reports)) {
      await _localDb.insert('api_cache', {
        'url': ApiEndpoints.reports,
        'response': jsonEncode(data),
        'updated_at': DateTime.now().toIso8601String()
      });
    }
  }

  // --- Background Outbox Sync (Push) ---
  Future<void> _triggerSync() async {
    if (_isSyncing) return;
    final queue = await _localDb.query('sync_queue', orderBy: 'id ASC');
    if (queue.isEmpty) return;

    _isSyncing = true;
    debugPrint('[SyncInterceptor] Triggering background synchronization. Queue size: ${queue.length}');

    final token = await SecureStorage.instance.getAccessToken();
    final syncDio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ),
    );

    try {
      for (var item in queue) {
        final queueId = item['id'] as int;
        final endpoint = item['endpoint'] as String;
        final method = item['method'] as String;
        final bodyStr = item['body'] as String?;
        final tableName = item['table_name'] as String?;
        final localId = item['local_id'] as int?;

        final payload = bodyStr != null ? jsonDecode(bodyStr) : null;
        Response? response;

        if (method == 'POST') {
          response = await syncDio.post(endpoint, data: payload);
        } else if (method == 'PUT') {
          response = await syncDio.put(endpoint, data: payload);
        } else if (method == 'DELETE') {
          response = await syncDio.delete(endpoint);
        }

        if (response != null && response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
          // If we created a record, map its temp negative ID to the real server-allocated ID
          if (method == 'POST' && tableName != null && localId != null) {
            final resData = response.data['data'];
            final realId = resData['id'] as int?;
            if (realId != null) {
              debugPrint('[SyncSync] Mapping offline temp ID $localId to real server ID $realId in table $tableName');
              
              // 1. Update the local row ID
              await _localDb.update(tableName, {'id': realId}, where: 'id = ?', whereArgs: [localId]);
              
              // 2. Cascade foreign keys locally
              if (tableName == 'categories') {
                await _localDb.update('expenses', {'category_id': realId}, where: 'category_id = ?', whereArgs: [localId]);
                await _localDb.update('incomes', {'category_id': realId}, where: 'category_id = ?', whereArgs: [localId]);
                await _localDb.update('budgets', {'category_id': realId}, where: 'category_id = ?', whereArgs: [localId]);
              }

              // 3. Rewrite any downstream payload in the sync queue that references the temp ID
              await _rewritePendingQueueIds(localId, realId, tableName);
            }
          }

          // Delete from queue
          await _localDb.delete('sync_queue', where: 'id = ?', whereArgs: [queueId]);
        }
      }
      debugPrint('[SyncInterceptor] Synchronization completed successfully.');
    } catch (e) {
      debugPrint('[SyncInterceptor] Sync failed: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _rewritePendingQueueIds(int tempId, int realId, String tableName) async {
    final pendingQueue = await _localDb.query('sync_queue');
    for (var item in pendingQueue) {
      final queueId = item['id'] as int;
      final bodyStr = item['body'] as String?;
      if (bodyStr == null) continue;

      var body = jsonDecode(bodyStr);
      bool dirty = false;

      if (tableName == 'categories' && body is Map && body['category_id'] == tempId) {
        body['category_id'] = realId;
        dirty = true;
      }

      if (dirty) {
        await _localDb.update('sync_queue', {'body': jsonEncode(body)}, where: 'id = ?', whereArgs: [queueId]);
      }
    }
  }

  // --- Patches cached dashboard metrics to reflect offline modifications ---
  Future<Map<String, dynamic>> _patchDashboardOffline(Map<String, dynamic> cache) async {
    final patched = Map<String, dynamic>.from(cache);
    final queue = await _localDb.query('sync_queue');

    double offlineIncome = 0;
    double offlineExpense = 0;
    final List<dynamic> recentTx = List.from(patched['ringkasan_transaksi'] ?? []);

    for (var item in queue) {
      final endpoint = item['endpoint'] as String;
      final method = item['method'] as String;
      final bodyStr = item['body'] as String?;
      if (bodyStr == null) continue;

      final body = jsonDecode(bodyStr);
      final nominal = (body['nominal'] as num?)?.toDouble() ?? 0.0;

      if (method == 'POST') {
        if (endpoint.contains(ApiEndpoints.expenses)) {
          offlineExpense += nominal;
          recentTx.insert(0, {
            'id': item['local_id'],
            'type': 'expense',
            'category': 'Offline (Sync Pending)',
            'category_icon': 'receipt',
            'category_color': '#9E9E9E',
            'nominal': nominal,
            'tanggal': body['tanggal'] ?? DateTime.now().toIso8601String(),
            'catatan': body['catatan'] ?? '',
          });
        } else if (endpoint.contains(ApiEndpoints.incomes)) {
          offlineIncome += nominal;
          recentTx.insert(0, {
            'id': item['local_id'],
            'type': 'income',
            'category': 'Offline (Sync Pending)',
            'category_icon': 'trending_up',
            'category_color': '#9E9E9E',
            'nominal': nominal,
            'tanggal': body['tanggal'] ?? DateTime.now().toIso8601String(),
            'catatan': body['catatan'] ?? '',
          });
        }
      }
    }

    patched['total_saldo'] = (patched['total_saldo'] as num).toDouble() + offlineIncome - offlineExpense;
    patched['total_pemasukan'] = (patched['total_pemasukan'] as num).toDouble() + offlineIncome;
    patched['total_pengeluaran'] = (patched['total_pengeluaran'] as num).toDouble() + offlineExpense;
    patched['sisa_budget'] = (patched['sisa_budget'] as num).toDouble() - offlineExpense;
    
    // Truncate to top 5 transactions
    if (recentTx.length > 5) {
      patched['ringkasan_transaksi'] = recentTx.sublist(0, 5);
    } else {
      patched['ringkasan_transaksi'] = recentTx;
    }

    return patched;
  }

  // Helper parser for local actions
  String? _getTableNameFromPath(String path) {
    if (path.contains(ApiEndpoints.categories)) return 'categories';
    if (path.contains(ApiEndpoints.expenses)) return 'expenses';
    if (path.contains(ApiEndpoints.incomes)) return 'incomes';
    if (path.contains(ApiEndpoints.budgets)) return 'budgets';
    if (path.contains(ApiEndpoints.savings)) return 'savings';
    return null;
  }

  int? _getIdFromPath(String path) {
    final parts = path.split('/');
    if (parts.isEmpty) return null;
    return int.tryParse(parts.last);
  }

  Map<String, dynamic> _cleanDateTimeFields(Map<String, dynamic> item) {
    final clean = Map<String, dynamic>.from(item);
    if (clean['created_at'] is String) {
      // Just keep String formatting
    }
    if (clean['updated_at'] is String) {
      // Just keep String formatting
    }
    return clean;
  }

  Response _mockSuccess(dynamic data, {int statusCode = 200, Map<String, dynamic>? extra, String message = 'Success'}) {
    final payload = {
      'success': true,
      'message': message,
      'data': data,
    };
    if (extra != null) {
      payload.addAll(extra);
    }
    return Response(
      requestOptions: RequestOptions(path: ''),
      data: payload,
      statusCode: statusCode,
    );
  }
}
