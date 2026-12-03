import 'package:flutter/widgets.dart';

/// One place for every icon in the app (Phosphor Icons).
/// Uses the Phosphor fonts from the phosphor_flutter package directly,
/// because Flutter 3.47 no longer lets packages extend IconData.
const _pkg = 'phosphor_flutter';

class AppIcons {
  AppIcons._();

  // Navigation
  static const IconData home = IconData(0xe2c2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData homeFill = IconData(0xe2c2, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData search = IconData(0xe30c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData searchFill = IconData(0xe30c, fontFamily: 'PhosphorBold', fontPackage: _pkg);
  static const IconData add = IconData(0xe3d4, fontFamily: 'PhosphorBold', fontPackage: _pkg);
  static const IconData addCircle = IconData(0xe3d6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData back = IconData(0xe058, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData close = IconData(0xe4f6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData menu = IconData(0xe2f0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData more = IconData(0xe1fe, fontFamily: 'PhosphorBold', fontPackage: _pkg);
  static const IconData moreVert = IconData(0xe208, fontFamily: 'PhosphorBold', fontPackage: _pkg);
  static const IconData caretDown = IconData(0xe136, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData caretRight = IconData(0xe13a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData arrowUp = IconData(0xe08e, fontFamily: 'PhosphorBold', fontPackage: _pkg);

  // Post actions
  static const IconData heart = IconData(0xe2a8, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData heartFill = IconData(0xe2a8, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData comment = IconData(0xe168, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData commentFill = IconData(0xe168, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData send = IconData(0xe398, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData sendFill = IconData(0xe398, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData bookmark = IconData(0xe0ea, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData bookmarkFill = IconData(0xe0ea, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData multiple = IconData(0xe1cc, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData chats = IconData(0xe180, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData messenger = IconData(0xe16c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);

  // People
  static const IconData user = IconData(0xe4c2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData userPlus = IconData(0xe4d0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData userMinus = IconData(0xe4ce, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData tagged = IconData(0xe4d2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData verified = IconData(0xe606, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData at = IconData(0xe0ac, fontFamily: 'PhosphorBold', fontPackage: _pkg);

  // Media
  static const IconData camera = IconData(0xe10e, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData cameraFill = IconData(0xe10e, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData image = IconData(0xe2ca, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData imageBroken = IconData(0xe7a8, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData video = IconData(0xe4da, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData mic = IconData(0xe326, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData music = IconData(0xe340, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData grid = IconData(0xe464, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData phone = IconData(0xe3b8, fontFamily: 'PhosphorRegular', fontPackage: _pkg);

  // Misc
  static const IconData link = IconData(0xe2e2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData eye = IconData(0xe220, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData eyeSlash = IconData(0xe224, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData flag = IconData(0xe244, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData flagFill = IconData(0xe244, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData lock = IconData(0xe308, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData email = IconData(0xe0ac, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData location = IconData(0xe316, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData globe = IconData(0xe288, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData settings = IconData(0xe270, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData history = IconData(0xe1a0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData qrCode = IconData(0xe3e6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData logout = IconData(0xe42a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData sun = IconData(0xe472, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData moon = IconData(0xe330, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData info = IconData(0xe2ce, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData check = IconData(0xe184, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData checkFill = IconData(0xe184, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData searchOff = IconData(0xe30e, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData compose = IconData(0xe34c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const IconData google = IconData(0xe292, fontFamily: 'PhosphorBold', fontPackage: _pkg);
  static const IconData apple = IconData(0xe516, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const IconData logo = IconData(0xe00a, fontFamily: 'PhosphorFill', fontPackage: _pkg);
}