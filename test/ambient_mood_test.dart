import 'package:flutter_test/flutter_test.dart';
import 'package:polyflow/models/app_settings.dart';
import 'package:polyflow/theme/ambient_glass_mood.dart';

void main() {
  group('AmbientGlassMood persistence', () {
    test('fromStorage falls back to Calm Teal', () {
      expect(
        AmbientGlassMood.fromStorage(null).id,
        AmbientGlassMoodId.calmTeal,
      );
      expect(
        AmbientGlassMood.fromStorage('nope').id,
        AmbientGlassMoodId.calmTeal,
      );
    });

    test('round-trips every mood id through AppSettings', () {
      for (final mood in AmbientGlassMood.all) {
        final settings = AppSettings(ambientMoodId: mood.id.storageId);
        final restored = AmbientGlassMood.fromStorage(settings.ambientMoodId);
        expect(restored.id, mood.id);
        expect(restored.label, mood.label);
        expect(settings.toJson()['ambientMoodId'], mood.id.storageId);

        final fromJson = AppSettings.fromJson(settings.toJson());
        expect(fromJson.ambientMoodId, mood.id.storageId);
      }
    });

    test('copyWith preserves mood and check-off sound defaults', () {
      final base = AppSettings();
      expect(base.ambientMoodId, 'calmTeal');
      expect(base.checkOffSounds, isFalse);

      final updated = base.copyWith(
        ambientMoodId: AmbientGlassMoodId.midnightStudio.storageId,
        checkOffSounds: true,
      );
      expect(updated.ambientMoodId, 'midnightStudio');
      expect(updated.checkOffSounds, isTrue);
      expect(updated.magicScheduleStartTime, base.magicScheduleStartTime);
    });

    test('AmbientGlass.apply updates notifier', () {
      AmbientGlass.apply(AmbientGlassMood.calmTeal);
      AmbientGlass.apply(AmbientGlassMood.warmDawn);
      expect(AmbientGlass.mood.id, AmbientGlassMoodId.warmDawn);
      AmbientGlass.apply(AmbientGlassMood.calmTeal);
    });
  });
}
