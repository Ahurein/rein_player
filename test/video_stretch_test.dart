import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/video_stretch_controller.dart';

void main() {
  test('frame scale is clamped between 50% and 200%', () {
    expect(VideoStretchController.clampScale(0.1), 0.5);
    expect(VideoStretchController.clampScale(3.0), 2.0);
    expect(VideoStretchController.clampScale(1.05), closeTo(1.05, 1e-9));
  });

  test('horizontal stretch widens the display aspect ratio', () {
    expect(
      VideoStretchController.stretchedAspect(
        width: 1920,
        height: 1080,
        horizontalScale: 1,
        verticalScale: 1,
      ),
      closeTo(16 / 9, 1e-9),
    );
    expect(
      VideoStretchController.stretchedAspect(
        width: 1920,
        height: 1080,
        horizontalScale: 1.1,
        verticalScale: 1,
      ),
      closeTo(16 / 9 * 1.1, 1e-9),
    );
  });

  test('vertical stretch makes the display aspect ratio taller', () {
    expect(
      VideoStretchController.stretchedAspect(
        width: 1920,
        height: 1080,
        horizontalScale: 1,
        verticalScale: 1.1,
      ),
      closeTo(16 / 9 / 1.1, 1e-9),
    );
  });

  test('rotated video swaps width and height', () {
    expect(
      VideoStretchController.stretchedAspect(
        width: 1280,
        height: 720,
        horizontalScale: 1,
        verticalScale: 1,
        rotation: 90,
      ),
      closeTo(720 / 1280, 1e-9),
    );
  });
}
