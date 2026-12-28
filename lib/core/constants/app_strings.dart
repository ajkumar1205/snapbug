class AppStrings {
  AppStrings._();

  static const String appName = 'SnapBug';
  static const String appSubtitle = 'Assistive QA Bug Collector';
  static const String appVersion = '0.1.0';

  // Home / Assistive Control
  static const String assistiveBallTitle = 'Assistive Ball';
  static const String ballActive = 'Active over other apps';
  static const String ballInactive = 'Paused';
  static const String startBall = 'Start Ball';
  static const String stopBall = 'Stop Ball';
  static const String setupPermissions = 'Setup & Permissions';
  static const String importScreenshot = 'Import Screenshot';
  static const String allReadyMessage =
      'All core permissions granted. Tap Start Ball to test any app.';
  static const String missingPermissionsMessage =
      'Grant the required permissions below for instant floating capture.';

  // Permissions
  static const String permOverlayTitle = 'Display over other apps';
  static const String permOverlayDesc =
      'Required to keep the floating assistive ball visible above other apps.';
  static const String permAccessibilityTitle = 'SnapBug Capture Service';
  static const String permAccessibilityDesc =
      'Takes instant screenshots on tap without repeated system popups and detects the active app package.';
  static const String permRestrictedTip =
      'Android 13+ sideload tip: if the toggle is grayed out, open App Info → ⋮ → Allow restricted settings.';
  static const String permMicTitle = 'Microphone';
  static const String permMicDesc =
      'Used to attach voice notes describing each highlighted issue.';
  static const String permNotificationsTitle = 'Notifications';
  static const String permNotificationsDesc =
      'Shows the persistent service control notification with Capture & Stop actions.';
  static const String permBatteryTitle = 'Battery Optimization (Optional)';
  static const String permBatteryDesc =
      'Helps prevent Android from closing the floating ball in the background.';
  static const String statusGranted = 'Granted';
  static const String statusRequired = 'Enable';
  static const String openAppInfo = 'App Info';
  static const String androidVersionWarning =
      'Instant capture requires Android 11 (API 30) or higher. You can still import screenshots manually.';

  // Collections
  static const String collections = 'Collections';
  static const String newCollection = 'New Collection';
  static const String editCollection = 'Edit Collection';
  static const String deleteCollection = 'Delete Collection';
  static const String deleteCollectionConfirm =
      'Delete this collection and all its saved screenshots and voice notes?';
  static const String collectionNameHint = 'e.g., Ghumakkadi App';
  static const String collectionNameLabel = 'Collection Name';
  static const String packageNameLabel = 'Linked App Package (optional)';
  static const String packageNameHint = 'e.g., com.example.myapp';
  static const String descriptionLabel = 'Description (optional)';
  static const String descriptionHint = 'Notes about this app or test cycle';
  static const String noCollectionsTitle = 'No collections yet';
  static const String noCollectionsSubtitle =
      'Create a collection per app you test, or capture a screen and create one on the fly.';
  static const String exportCollection = 'Export ZIP';
  static const String exporting = 'Packaging collection...';
  static const String exportReady = 'Export ready to share';
  static const String exportEmpty = 'Add at least one issue before exporting.';

  // Issues
  static const String noIssuesTitle = 'No issues captured yet';
  static const String noIssuesSubtitle =
      'Tap the floating assistive ball over any app to capture, highlight, and record a voice note.';
  static const String searchIssuesHint = 'Search issues or package...';
  static const String saveIssue = 'Save Issue';
  static const String issueTitleLabel = 'Short Title (optional)';
  static const String issueTitleHint = 'e.g., Header button clips on scroll';
  static const String issueNoteLabel = 'Written Note (optional)';
  static const String issueNoteHint = 'Add extra context or reproduction steps';
  static const String severityLabel = 'Severity';
  static const String selectCollectionLabel = 'Save to Collection';
  static const String detectedAppPrefix = 'App:';
  static const String voiceNoteTitle = 'Voice Note';
  static const String recordVoiceNote = 'Tap to record';
  static const String stopRecording = 'Tap to stop';
  static const String reRecord = 'Re-record';
  static const String discardCaptureTitle = 'Discard capture?';
  static const String discardCaptureMessage =
      'Your highlights and voice note for this screenshot will be lost.';
  static const String discard = 'Discard';
  static const String keepEditing = 'Keep Editing';
  static const String deleteIssue = 'Delete Issue';
  static const String deleteIssueConfirm =
      'Delete this issue along with its screenshots and voice note?';
  static const String annotatedView = 'Highlighted';
  static const String rawView = 'Original';
  static const String savedToCollection = 'Issue saved to collection';
  static const String updateIssue = 'Save Changes';

  // Common
  static const String cancel = 'Cancel';
  static const String create = 'Create';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String all = 'All';
  static const String done = 'Done';
  static const String next = 'Save & Attach';
}
