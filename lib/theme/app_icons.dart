import 'package:flutter/widgets.dart';

/// Icons used in the app, from the Phosphor icon set
/// (https://phosphoricons.com). Light weight for normal icons, Fill for
/// selected states.
///
/// These read the font that ships with the `phosphor_flutter` package
/// directly, because that package's own Dart classes no longer compile on
/// current Flutter versions. To add an icon, look up its code point in
/// `phosphor_icons_light.dart` (or `_fill.dart`) inside that package.
abstract final class AppIcons {
  static const IconData arrowClockwise = IconData(
    0xe036,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData arrowLeft = IconData(
    0xe058,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData arrowSquareOut = IconData(
    0xe5de,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData arrowUpRight = IconData(
    0xe092,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData arrowsSplit = IconData(
    0xed3c,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData bank = IconData(
    0xe0b4,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData calendarBlank = IconData(
    0xe10a,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData calendarCheck = IconData(
    0xe712,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData camera = IconData(
    0xe10e,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData caretRight = IconData(
    0xe13a,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData chartLineUp = IconData(
    0xe156,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData checkCircle = IconData(
    0xe184,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData cloudSlash = IconData(
    0xe1b6,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData coins = IconData(
    0xe78e,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData eye = IconData(
    0xe220,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData eyeSlash = IconData(
    0xe224,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData fileArrowUp = IconData(
    0xe61e,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData filePdf = IconData(
    0xe702,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData fileImage = IconData(
    0xea24,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData fileXls = IconData(
    0xeb22,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData fileText = IconData(
    0xe23a,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData gear = IconData(
    0xe270,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData hourglassMedium = IconData(
    0xe2b8,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData identificationCard = IconData(
    0xe2c8,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData list = IconData(
    0xe2f0,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData lock = IconData(
    0xe2fa,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData magnifyingGlass = IconData(
    0xe30c,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData mapPinPlus = IconData(
    0xe314,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData money = IconData(
    0xe588,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData paperclip = IconData(
    0xe39a,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData pencilSimple = IconData(
    0xe3b4,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData percent = IconData(
    0xe3b6,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData plus = IconData(
    0xe3d4,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData question = IconData(
    0xe3e8,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData receipt = IconData(
    0xe3ec,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData shapes = IconData(
    0xec5e,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData shoppingCart = IconData(
    0xe41e,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData sidebarSimple = IconData(
    0xec24,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData signOut = IconData(
    0xe42a,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData slidersHorizontal = IconData(
    0xe434,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData squaresFour = IconData(
    0xe464,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData trash = IconData(
    0xe4a6,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData truck = IconData(
    0xe4b4,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData uploadSimple = IconData(
    0xe4c0,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData user = IconData(
    0xe4c2,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData userMinus = IconData(
    0xe4ce,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData userPlus = IconData(
    0xe4d0,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData users = IconData(
    0xe4d6,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData wallet = IconData(
    0xe68a,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData warehouse = IconData(
    0xecd4,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData warning = IconData(
    0xe4e0,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData x = IconData(
    0xe4f6,
    fontFamily: _light,
    fontPackage: _package,
  );
  static const IconData circleFill = IconData(
    0xe18a,
    fontFamily: _fill,
    fontPackage: _package,
  );
  static const IconData fileTextFill = IconData(
    0xe23a,
    fontFamily: _fill,
    fontPackage: _package,
  );
  static const IconData squaresFourFill = IconData(
    0xe464,
    fontFamily: _fill,
    fontPackage: _package,
  );
  static const IconData usersFill = IconData(
    0xe4d6,
    fontFamily: _fill,
    fontPackage: _package,
  );
  static const IconData walletFill = IconData(
    0xe68a,
    fontFamily: _fill,
    fontPackage: _package,
  );

  static const _package = 'phosphor_flutter';
  static const _light = 'PhosphorLight';
  static const _fill = 'PhosphorFill';
}
