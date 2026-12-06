import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/market/coingecko_provider.dart';
import 'package:stocks_tracker/data/market/logo_service.dart';
import 'package:stocks_tracker/domain/models/models.dart';

import '../support/test_app.dart';

const voo = Asset(
  symbol: 'VOO',
  name: 'Vanguard S&P 500 ETF',
  market: Market.us,
  kind: AssetKind.etf,
  currency: 'USD',
);
const nope = Asset(
  symbol: 'NOPE',
  name: 'Sin logo',
  market: Market.us,
  kind: AssetKind.stock,
  currency: 'USD',
);
const btc = Asset(
  symbol: 'BTC',
  name: 'Bitcoin',
  market: Market.crypto,
  kind: AssetKind.crypto,
  currency: 'USD',
  providerRef: 'bitcoin',
);
const bvl = Asset(
  symbol: 'ALICORC1',
  name: 'Alicorp',
  market: Market.bvl,
  kind: AssetKind.stock,
  currency: 'PEN',
);

final png = [137, 80, 78, 71, 1, 2, 3];

void main() {
  late AppDatabase db;
  late List<Uri> calls;
  late DateTime now;
  var down = false;

  LogoService service() {
    final client = MockClient((req) async {
      calls.add(req.url);
      if (down) throw http.ClientException('sin red');
      final path = req.url.path;
      if (path == '/image-stock/VOO.png' || path == '/btc.png') {
        return http.Response.bytes(
          png,
          200,
          headers: {'content-type': 'image/png'},
        );
      }
      if (path == '/api/v3/coins/markets') {
        return http.Response(
          jsonEncode([
            {'id': 'bitcoin', 'image': 'https://img.example/btc.png'},
          ]),
          200,
        );
      }
      return http.Response('Not found', 404);
    });
    return LogoService(
      db: db,
      client: client,
      coinGecko: CoinGeckoProvider(client, () async => null),
      now: () => now,
    );
  }

  setUp(() {
    db = memoryDb();
    calls = [];
    now = DateTime.utc(2026, 12, 5);
    down = false;
  });
  tearDown(() => db.close());

  test('downloads US and crypto logos once; BVL has no source', () async {
    final logos = service();
    expect(await logos.sync([voo, btc, bvl]), isTrue);
    final all = await logos.all();
    expect(all.keys, unorderedEquals(['us:VOO', 'crypto:bitcoin']));
    expect(all['us:VOO']!.bytes, png);
    expect(all['us:VOO']!.onDark, isFalse);

    calls.clear();
    expect(await logos.sync([voo, btc, bvl]), isFalse);
    expect(calls, isEmpty);
  });

  test('a missing logo is retried only after 30 days', () async {
    final logos = service();
    await logos.sync([nope]);
    expect(await logos.all(), isEmpty);

    calls.clear();
    now = now.add(const Duration(days: 29));
    await logos.sync([nope]);
    expect(calls, isEmpty);

    now = now.add(const Duration(days: 2));
    await logos.sync([nope]);
    expect(calls, hasLength(1));
  });

  test('a network error records nothing; it retries after a pause', () async {
    final logos = service();
    down = true;
    expect(await logos.sync([voo]), isFalse);
    down = false;
    // The next refresh, a minute later, does not ask yet.
    now = now.add(const Duration(minutes: 1));
    calls.clear();
    expect(await logos.sync([voo]), isFalse);
    expect(calls, isEmpty);
    now = now.add(LogoService.backoff);
    expect(await logos.sync([voo]), isTrue);
  });

  test('CoinGecko refusing the list (rate limit) is retried later', () async {
    final logos = service();
    down = true;
    expect(await logos.sync([btc]), isFalse);
    expect(await logos.all(), isEmpty);
    down = false;
    now = now.add(LogoService.backoff);
    expect(await logos.sync([btc]), isTrue);
    expect((await logos.all()).keys, ['crypto:bitcoin']);
  });

  test('only US stocks and coins with an id have a logo source', () {
    expect(logoKey(voo), 'us:VOO');
    expect(logoKey(btc), 'crypto:bitcoin');
    expect(logoKey(bvl), isNull);
  });

  group('needsDarkDisc', () {
    /// A 40×40 logo: a 20×20 square of [ink] on [background].
    Uint8List logo(img.Color background, img.Color ink) {
      final image = img.Image(width: 40, height: 40, numChannels: 4)
        ..clear(background);
      img.fillRect(image, x1: 10, y1: 10, x2: 29, y2: 29, color: ink);
      return img.encodePng(image);
    }

    final clear = img.ColorRgba8(0, 0, 0, 0);
    final white = img.ColorRgba8(255, 255, 255, 255);
    final navy = img.ColorRgba8(20, 30, 120, 255);

    test('white on transparent needs the dark disc', () {
      expect(LogoService.needsDarkDisc(logo(clear, white)), isTrue);
    });
    test('dark on transparent keeps the white disc', () {
      expect(LogoService.needsDarkDisc(logo(clear, navy)), isFalse);
    });
    test('an opaque white background keeps the white disc', () {
      expect(LogoService.needsDarkDisc(logo(white, navy)), isFalse);
    });
    test('bytes that are not an image keep the white disc', () {
      expect(LogoService.needsDarkDisc(Uint8List.fromList(png)), isFalse);
    });
  });
}
