import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:http/http.dart' as http;
import 'package:vault_quest/data/sync/sheet_sync_engine.dart';

/// Reads and writes the data rows of the "Transactions" tab.
abstract class SheetGateway {
  /// All data rows below the header, as raw cell values.
  Future<List<List<Object?>>> readRows();

  /// Replaces the data rows. [previousRowCount] is how many rows [readRows]
  /// returned, so leftover rows below the new data can be cleared.
  Future<void> writeRows(
    List<List<Object?>> rows, {
    required int previousRowCount,
  });
}

/// [SheetGateway] backed by the Google Sheets API.
///
/// Uses only the `drive.file` permission: the app can see and change the
/// spreadsheets it created, and nothing else in the player's Drive.
class GoogleSheetsGateway implements SheetGateway {
  GoogleSheetsGateway(http.Client client, this.spreadsheetId)
    : _sheets = sheets.SheetsApi(client);

  final String spreadsheetId;
  final sheets.SheetsApi _sheets;

  static const String _spreadsheetMime =
      'application/vnd.google-apps.spreadsheet';

  /// Private Drive property marking the spreadsheet as a player's VaultQuest
  /// sheet, so another device signed in to the same Google account finds it.
  static const String _playerProperty = 'vaultquestPlayer';

  static String spreadsheetUrl(String id) =>
      'https://docs.google.com/spreadsheets/d/$id';

  @override
  Future<List<List<Object?>>> readRows() async {
    final range = await _sheets.spreadsheets.values.get(
      spreadsheetId,
      '${SheetLayout.tabName}!A2:${SheetLayout.lastColumn}',
      majorDimension: 'ROWS',
      // Raw numbers, and dates typed in the sheet as serial numbers, so the
      // sheet's locale formatting never gets in the way.
      valueRenderOption: 'UNFORMATTED_VALUE',
      dateTimeRenderOption: 'SERIAL_NUMBER',
    );
    return [for (final row in range.values ?? const []) List<Object?>.of(row)];
  }

  @override
  Future<void> writeRows(
    List<List<Object?>> rows, {
    required int previousRowCount,
  }) async {
    await _sheets.spreadsheets.values.update(
      sheets.ValueRange(
        majorDimension: 'ROWS',
        values: [SheetLayout.headers, ...rows],
      ),
      spreadsheetId,
      '${SheetLayout.tabName}!A1',
      valueInputOption: 'RAW',
    );
    if (previousRowCount > rows.length) {
      await _sheets.spreadsheets.values.clear(
        sheets.ClearValuesRequest(),
        spreadsheetId,
        '${SheetLayout.tabName}!A${rows.length + 2}:'
        '${SheetLayout.lastColumn}${previousRowCount + 1}',
      );
    }
  }

  /// Finds the player's VaultQuest spreadsheet in their Drive, or creates
  /// one, and makes sure it has a "Transactions" tab. Returns its ID.
  static Future<String> findOrCreate(
    http.Client client, {
    required String playerKey,
    required String title,
  }) async {
    final driveApi = drive.DriveApi(client);
    final escaped = playerKey.replaceAll(r'\', r'\\').replaceAll("'", r"\'");
    final existing = await driveApi.files.list(
      q:
          "mimeType='$_spreadsheetMime' and trashed=false and "
          "appProperties has { key='$_playerProperty' and value='$escaped' }",
      spaces: 'drive',
      pageSize: 1,
      $fields: 'files(id)',
    );
    final found = existing.files?.firstOrNull?.id;
    if (found != null) {
      await _ensureLayout(sheets.SheetsApi(client), found, fresh: false);
      return found;
    }

    final created = await driveApi.files.create(
      drive.File(
        name: title,
        mimeType: _spreadsheetMime,
        appProperties: {_playerProperty: playerKey},
      ),
      $fields: 'id',
    );
    final id = created.id!;
    await _ensureLayout(sheets.SheetsApi(client), id, fresh: true);
    return id;
  }

  static Future<void> _ensureLayout(
    sheets.SheetsApi api,
    String id, {
    required bool fresh,
  }) async {
    final spreadsheet = await api.spreadsheets.get(
      id,
      $fields: 'sheets.properties',
    );
    final tabs = spreadsheet.sheets ?? const <sheets.Sheet>[];
    final existingTab = tabs
        .map((s) => s.properties)
        .whereType<sheets.SheetProperties>()
        .where((p) => p.title == SheetLayout.tabName)
        .firstOrNull;
    if (existingTab != null) return;

    final requests = <sheets.Request>[];
    int tabId;
    if (fresh && tabs.length == 1 && tabs.first.properties?.sheetId != null) {
      // A new spreadsheet comes with one empty "Sheet1": rename it.
      tabId = tabs.first.properties!.sheetId!;
      requests.add(
        sheets.Request(
          updateSheetProperties: sheets.UpdateSheetPropertiesRequest(
            properties: sheets.SheetProperties(
              sheetId: tabId,
              title: SheetLayout.tabName,
              gridProperties: sheets.GridProperties(frozenRowCount: 1),
            ),
            fields: 'title,gridProperties.frozenRowCount',
          ),
        ),
      );
    } else {
      tabId = DateTime.now().millisecondsSinceEpoch % 1000000000;
      requests.add(
        sheets.Request(
          addSheet: sheets.AddSheetRequest(
            properties: sheets.SheetProperties(
              sheetId: tabId,
              title: SheetLayout.tabName,
              gridProperties: sheets.GridProperties(frozenRowCount: 1),
            ),
          ),
        ),
      );
    }
    // Keep the Date column as plain text so `2026-12-14` stays as typed.
    requests.add(
      sheets.Request(
        repeatCell: sheets.RepeatCellRequest(
          range: sheets.GridRange(
            sheetId: tabId,
            startRowIndex: 1,
            startColumnIndex: 1,
            endColumnIndex: 2,
          ),
          cell: sheets.CellData(
            userEnteredFormat: sheets.CellFormat(
              numberFormat: sheets.NumberFormat(type: 'TEXT'),
            ),
          ),
          fields: 'userEnteredFormat.numberFormat',
        ),
      ),
    );
    requests.add(
      sheets.Request(
        repeatCell: sheets.RepeatCellRequest(
          range: sheets.GridRange(
            sheetId: tabId,
            startRowIndex: 0,
            endRowIndex: 1,
          ),
          cell: sheets.CellData(
            userEnteredFormat: sheets.CellFormat(
              textFormat: sheets.TextFormat(bold: true),
            ),
          ),
          fields: 'userEnteredFormat.textFormat.bold',
        ),
      ),
    );
    await api.spreadsheets.batchUpdate(
      sheets.BatchUpdateSpreadsheetRequest(requests: requests),
      id,
    );
    await api.spreadsheets.values.update(
      sheets.ValueRange(values: [SheetLayout.headers]),
      id,
      '${SheetLayout.tabName}!A1',
      valueInputOption: 'RAW',
    );
  }
}
