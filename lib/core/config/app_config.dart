/// Where the app talks to. The real Shura server is the default; a build can
/// point somewhere else with `--dart-define=SHURA_API=http://host:8080/...`,
/// and the sign-in screen lets the user change it (saved on the device).
abstract final class AppConfig {
  static const realServer = 'https://shurasystem.com/v8/server/web/index.php';

  static const _fromBuild = String.fromEnvironment('SHURA_API');

  /// The address used when nothing was saved on the device.
  static String get defaultServer => _fromBuild.isEmpty ? realServer : _fromBuild;

  /// Web host that shared folder/page links point at.
  static const linkHost = 'shurasystem.com';
}
