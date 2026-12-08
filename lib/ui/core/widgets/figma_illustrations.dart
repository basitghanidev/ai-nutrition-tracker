import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Helper to place a Figma percentage-inset SVG layer cleanly inside a sized box.
class _InsetLayer extends StatelessWidget {
  const _InsetLayer({
    required this.asset,
    required this.width,
    required this.height,
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  });

  final String asset;
  final double width;
  final double height;
  final double top;
  final double right;
  final double bottom;
  final double left;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: height * top,
      right: width * right,
      bottom: height * bottom,
      left: width * left,
      child: SvgPicture.asset(asset, fit: BoxFit.contain),
    );
  }
}

class OnboardingEatHealthyIllustration extends StatelessWidget {
  const OnboardingEatHealthyIllustration({super.key, this.size = 282});

  final double size;

  @override
  Widget build(BuildContext context) {
    const p = 'assets/images/illustrations';
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _InsetLayer(
              asset: '$p/onb1_bg.svg',
              width: size,
              height: size,
              top: 0,
              right: 0.0879,
              bottom: 0.2526,
              left: 0.0879,
            ),
            _InsetLayer(
              asset: '$p/onb1_shadow.svg',
              width: size,
              height: size,
              top: 0.8679,
              right: 0.1026,
              bottom: 0.0775,
              left: 0.4174,
            ),
            _InsetLayer(
              asset: '$p/onb1_table.svg',
              width: size,
              height: size,
              top: 0.863,
              right: 0.0613,
              bottom: 0.135,
              left: 0.0613,
            ),
            _InsetLayer(
              asset: '$p/onb1_character.svg',
              width: size,
              height: size,
              top: 0.1493,
              right: 0.251,
              bottom: 0.136,
              left: 0.251,
            ),
            _InsetLayer(
              asset: '$p/onb1_water.svg',
              width: size,
              height: size,
              top: 0.6982,
              right: 0.4755,
              bottom: 0.1082,
              left: 0.4513,
            ),
            _InsetLayer(
              asset: '$p/onb1_bowl.svg',
              width: size,
              height: size,
              top: 0.7385,
              right: 0.7201,
              bottom: 0.136,
              left: 0.0678,
            ),
            _InsetLayer(
              asset: '$p/onb1_oil.svg',
              width: size,
              height: size,
              top: 0.6845,
              right: 0.1724,
              bottom: 0.1139,
              left: 0.6698,
            ),
            _InsetLayer(
              asset: '$p/onb1_bubble.svg',
              width: size,
              height: size,
              top: 0.1058,
              right: 0.3122,
              bottom: 0.773,
              left: 0.555,
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingCookingIllustration extends StatelessWidget {
  const OnboardingCookingIllustration({super.key, this.size = 282});

  final double size;

  @override
  Widget build(BuildContext context) {
    const p = 'assets/images/illustrations';
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _InsetLayer(
              asset: '$p/onb2_bg.svg',
              width: size,
              height: size,
              top: 0.1658,
              right: 0.095,
              bottom: 0.1381,
              left: 0.095,
            ),
            _InsetLayer(
              asset: '$p/onb2_character.svg',
              width: size,
              height: size,
              top: 0.2193,
              right: 0.1315,
              bottom: 0.1126,
              left: 0.2491,
            ),
            _InsetLayer(
              asset: '$p/onb2_pots.svg',
              width: size,
              height: size,
              top: 0.4419,
              right: 0.3371,
              bottom: 0.1381,
              left: 0.1119,
            ),
            _InsetLayer(
              asset: '$p/onb2_jars.svg',
              width: size,
              height: size,
              top: 0.7332,
              right: 0.1153,
              bottom: 0.1381,
              left: 0.7512,
            ),
            _InsetLayer(
              asset: '$p/onb2_table.svg',
              width: size,
              height: size,
              top: 0.861,
              right: 0.0613,
              bottom: 0.137,
              left: 0.0613,
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingTrackIllustration extends StatelessWidget {
  const OnboardingTrackIllustration({super.key, this.size = 282});

  final double size;

  @override
  Widget build(BuildContext context) {
    const p = 'assets/images/illustrations';
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _InsetLayer(
              asset: '$p/onb3_bg.svg',
              width: size,
              height: size,
              top: 0.1024,
              right: 0.0869,
              bottom: 0.275,
              left: 0.0874,
            ),
            _InsetLayer(
              asset: '$p/onb3_shadow.svg',
              width: size,
              height: size,
              top: 0.8261,
              right: 0.1033,
              bottom: 0.068,
              left: 0.1033,
            ),
            _InsetLayer(
              asset: '$p/onb3_plant.svg',
              width: size,
              height: size,
              top: 0.4725,
              right: 0.6932,
              bottom: 0.2342,
              left: 0.127,
            ),
            _InsetLayer(
              asset: '$p/onb3_floor.svg',
              width: size,
              height: size,
              top: 0.7648,
              right: 0.0799,
              bottom: 0.2332,
              left: 0.0799,
            ),
            _InsetLayer(
              asset: '$p/onb3_device.svg',
              width: size,
              height: size,
              top: 0.1305,
              right: 0.3038,
              bottom: 0.1304,
              left: 0.3038,
            ),
            _InsetLayer(
              asset: '$p/onb3_character.svg',
              width: size,
              height: size,
              top: 0.212,
              right: 0.1281,
              bottom: 0.1116,
              left: 0.6118,
            ),
          ],
        ),
      ),
    );
  }
}

/// Deconstructed floating burger illustration used in the Home article card.
class HomeBurgerIllustration extends StatelessWidget {
  const HomeBurgerIllustration({
    super.key,
    this.width = 112,
    this.height = 121,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    const p = 'assets/images/illustrations';
    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _InsetLayer(
              asset: '$p/home_burger_bg.svg',
              width: width,
              height: height,
              top: 0.07,
              right: 0.0,
              bottom: 0.10,
              left: 0.0,
            ),
            _InsetLayer(
              asset: '$p/home_burger_shadows.svg',
              width: width,
              height: height,
              top: 0.19,
              right: 0.27,
              bottom: 0.08,
              left: 0.28,
            ),
            _InsetLayer(
              asset: '$p/home_burger_bread2.svg',
              width: width,
              height: height,
              top: 0.73,
              right: 0.23,
              bottom: 0.0,
              left: 0.28,
            ),
            _InsetLayer(
              asset: '$p/home_burger_lettuce.svg',
              width: width,
              height: height,
              top: 0.49,
              right: 0.22,
              bottom: 0.12,
              left: 0.24,
            ),
            _InsetLayer(
              asset: '$p/home_burger_cheese.svg',
              width: width,
              height: height,
              top: 0.47,
              right: 0.27,
              bottom: 0.24,
              left: 0.20,
            ),
            _InsetLayer(
              asset: '$p/home_burger_patty.svg',
              width: width,
              height: height,
              top: 0.36,
              right: 0.32,
              bottom: 0.42,
              left: 0.24,
            ),
            _InsetLayer(
              asset: '$p/home_burger_sauce.svg',
              width: width,
              height: height,
              top: 0.39,
              right: 0.11,
              bottom: 0.35,
              left: 0.07,
            ),
            _InsetLayer(
              asset: '$p/home_burger_pickles.svg',
              width: width,
              height: height,
              top: 0.24,
              right: 0.13,
              bottom: 0.47,
              left: 0.06,
            ),
            _InsetLayer(
              asset: '$p/home_burger_tomato.svg',
              width: width,
              height: height,
              top: 0.19,
              right: 0.41,
              bottom: 0.54,
              left: 0.19,
            ),
            _InsetLayer(
              asset: '$p/home_burger_bread1.svg',
              width: width,
              height: height,
              top: 0.0,
              right: 0.27,
              bottom: 0.73,
              left: 0.26,
            ),
          ],
        ),
      ),
    );
  }
}

/// Diet empty-state SVG group used in Favorites No Food / No Recipes screens.
class FavoritesEmptyIllustration extends StatelessWidget {
  const FavoritesEmptyIllustration({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    const p = 'assets/images/illustrations';
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            _InsetLayer(
              asset: '$p/fav_empty_0.svg',
              width: size,
              height: size,
              top: 0.3736,
              right: 0.6095,
              bottom: 0.5667,
              left: 0.3074,
            ),
            _InsetLayer(
              asset: '$p/fav_empty_1.svg',
              width: size,
              height: size,
              top: 0.4107,
              right: 0.5342,
              bottom: 0.5422,
              left: 0.3859,
            ),
            _InsetLayer(
              asset: '$p/fav_empty_2.svg',
              width: size,
              height: size,
              top: 0.3021,
              right: 0.4367,
              bottom: 0.6547,
              left: 0.5202,
            ),
            _InsetLayer(
              asset: '$p/fav_empty_3.svg',
              width: size,
              height: size,
              top: 0.4955,
              right: 0.5175,
              bottom: 0.4752,
              left: 0.4337,
            ),
            _InsetLayer(
              asset: '$p/fav_empty_4.svg',
              width: size,
              height: size,
              top: 0.4955,
              right: 0.3678,
              bottom: 0.4752,
              left: 0.5834,
            ),
            _InsetLayer(
              asset: '$p/fav_empty_5.svg',
              width: size,
              height: size,
              top: 0.052,
              right: 0.0,
              bottom: 0.052,
              left: 0.0,
            ),
          ],
        ),
      ),
    );
  }
}

/// Composite Chicken Tandoori SVG illustration matching Figma `101:578`.
class ChickenTandooriIllustration extends StatelessWidget {
  const ChickenTandooriIllustration({
    super.key,
    this.width = 81,
    this.height = 75,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    const p = 'assets/images/illustrations';
    // Normalized relative to the 21.6% x 9.22% Figma bounding box.
    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            _InsetLayer(
              asset: '$p/recipe_tandoori_0.svg',
              width: width,
              height: height,
              top: 0.15,
              right: 0.22,
              bottom: 0.61,
              left: 0.56,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_1.svg',
              width: width,
              height: height,
              top: 0.15,
              right: 0.28,
              bottom: 0.65,
              left: 0.56,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_2.svg',
              width: width,
              height: height,
              top: 0.31,
              right: 0.10,
              bottom: 0.14,
              left: 0.10,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_3.svg',
              width: width,
              height: height,
              top: 0.58,
              right: 0.10,
              bottom: 0.14,
              left: 0.10,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_4.svg',
              width: width,
              height: height,
              top: 0.73,
              right: 0.17,
              bottom: 0.08,
              left: 0.66,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_5.svg',
              width: width,
              height: height,
              top: 0.74,
              right: 0.25,
              bottom: 0.17,
              left: 0.67,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_6.svg',
              width: width,
              height: height,
              top: 0.73,
              right: 0.66,
              bottom: 0.08,
              left: 0.17,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_7.svg',
              width: width,
              height: height,
              top: 0.74,
              right: 0.74,
              bottom: 0.17,
              left: 0.18,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_8.svg',
              width: width,
              height: height,
              top: 0.36,
              right: 0.63,
              bottom: 0.40,
              left: 0.14,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_9.svg',
              width: width,
              height: height,
              top: 0.85,
              right: 0.0,
              bottom: 0.07,
              left: 0.0,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_10.svg',
              width: width,
              height: height,
              top: 0.93,
              right: 0.13,
              bottom: 0.0,
              left: 0.13,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_11.svg',
              width: width,
              height: height,
              top: 0.28,
              right: 0.33,
              bottom: 0.32,
              left: 0.30,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_12.svg',
              width: width,
              height: height,
              top: 0.32,
              right: 0.41,
              bottom: 0.45,
              left: 0.34,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_13.svg',
              width: width,
              height: height,
              top: 0.0,
              right: 0.56,
              bottom: 0.80,
              left: 0.36,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_14.svg',
              width: width,
              height: height,
              top: 0.0,
              right: 0.39,
              bottom: 0.80,
              left: 0.53,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_13.svg',
              width: width,
              height: height,
              top: 0.0,
              right: 0.73,
              bottom: 0.80,
              left: 0.19,
            ),
            _InsetLayer(
              asset: '$p/recipe_tandoori_15.svg',
              width: width,
              height: height,
              top: 0.78,
              right: 0.03,
              bottom: 0.14,
              left: 0.03,
            ),
          ],
        ),
      ),
    );
  }
}
