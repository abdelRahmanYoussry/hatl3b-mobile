import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'loc_ar.dart';
import 'loc_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Loc
/// returned by `Loc.of(context)`.
///
/// Applications need to include `Loc.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/loc.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Loc.localizationsDelegates,
///   supportedLocales: Loc.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Loc.supportedLocales
/// property.
abstract class Loc {
  Loc(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Loc of(BuildContext context) {
    return Localizations.of<Loc>(context, Loc)!;
  }

  static const LocalizationsDelegate<Loc> delegate = _LocDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'),
    Locale('en'),
  ];

  /// No description provided for @app_name.
  ///
  /// In ar, this message translates to:
  /// **'هتلعب'**
  String get app_name;

  /// No description provided for @splash_loading.
  ///
  /// In ar, this message translates to:
  /// **'بنجهّز الملعب…'**
  String get splash_loading;

  /// No description provided for @home_tagline.
  ///
  /// In ar, this message translates to:
  /// **'تحدّي المعلومات مع صحابك'**
  String get home_tagline;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'Franco'**
  String get language;

  /// No description provided for @start_playing.
  ///
  /// In ar, this message translates to:
  /// **'يلا نلعب'**
  String get start_playing;

  /// No description provided for @new_game.
  ///
  /// In ar, this message translates to:
  /// **'لعبة جديدة'**
  String get new_game;

  /// No description provided for @my_games.
  ///
  /// In ar, this message translates to:
  /// **'ألعابي'**
  String get my_games;

  /// No description provided for @home_play.
  ///
  /// In ar, this message translates to:
  /// **'يلا نلعب!'**
  String get home_play;

  /// No description provided for @home_continue.
  ///
  /// In ar, this message translates to:
  /// **'كمّل الجيم'**
  String get home_continue;

  /// No description provided for @home_sign_in.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول'**
  String get home_sign_in;

  /// No description provided for @home_new_categories.
  ///
  /// In ar, this message translates to:
  /// **'فئات جديدة'**
  String get home_new_categories;

  /// No description provided for @home_free_game.
  ///
  /// In ar, this message translates to:
  /// **'جيم مجاني'**
  String get home_free_game;

  /// No description provided for @home_games_count.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{جيم واحد} =2{جيمين} few{{count} جيمات} other{{count} جيم}}'**
  String home_games_count(int count);

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @how_to_play.
  ///
  /// In ar, this message translates to:
  /// **'إزاي تلعب'**
  String get how_to_play;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @settings_language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get settings_language;

  /// No description provided for @settings_sounds.
  ///
  /// In ar, this message translates to:
  /// **'الأصوات'**
  String get settings_sounds;

  /// No description provided for @settings_music.
  ///
  /// In ar, this message translates to:
  /// **'الموسيقى'**
  String get settings_music;

  /// No description provided for @settings_music_loop.
  ///
  /// In ar, this message translates to:
  /// **'تكرار الموسيقى'**
  String get settings_music_loop;

  /// No description provided for @settings_version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String settings_version(String version);

  /// No description provided for @privacy_policy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacy_policy;

  /// No description provided for @terms.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get terms;

  /// No description provided for @guest_title.
  ///
  /// In ar, this message translates to:
  /// **'مش مسجل دخول'**
  String get guest_title;

  /// No description provided for @guest_body.
  ///
  /// In ar, this message translates to:
  /// **'سجّل عشان جيماتك ورصيدك يتحفظوا على حسابك'**
  String get guest_body;

  /// No description provided for @delete_account.
  ///
  /// In ar, this message translates to:
  /// **'مسح الحساب'**
  String get delete_account;

  /// No description provided for @logout_confirm_title.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get logout_confirm_title;

  /// No description provided for @logout_confirm_body.
  ///
  /// In ar, this message translates to:
  /// **'جيماتك ورصيدك محفوظين على حسابك، وترجعلهم لما تسجّل تاني.'**
  String get logout_confirm_body;

  /// No description provided for @logout_confirm_action.
  ///
  /// In ar, this message translates to:
  /// **'اخرج'**
  String get logout_confirm_action;

  /// No description provided for @delete_confirm_title.
  ///
  /// In ar, this message translates to:
  /// **'تمسح حسابك؟'**
  String get delete_confirm_title;

  /// No description provided for @delete_confirm_body.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك ({balance}) وكل ألعابك هيتمسحوا ومش هيرجعوا، والجيم المجاني مش هيتجدد لو عملت حساب تاني.'**
  String delete_confirm_body(String balance);

  /// No description provided for @delete_confirm_password.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة السر عشان تأكد'**
  String get delete_confirm_password;

  /// No description provided for @delete_confirm_action.
  ///
  /// In ar, this message translates to:
  /// **'امسح حسابي'**
  String get delete_confirm_action;

  /// No description provided for @account_deleted.
  ///
  /// In ar, this message translates to:
  /// **'حسابك اتمسح. نورتنا، ونستناك تاني!'**
  String get account_deleted;

  /// No description provided for @htp_helpers_title.
  ///
  /// In ar, this message translates to:
  /// **'وسائل المساعدة (كل فريق بيختار 3)'**
  String get htp_helpers_title;

  /// No description provided for @htp_steps_title.
  ///
  /// In ar, this message translates to:
  /// **'خطوات اللعب'**
  String get htp_steps_title;

  /// No description provided for @htp_after_question.
  ///
  /// In ar, this message translates to:
  /// **'بعد ما تشوف السؤال'**
  String get htp_after_question;

  /// No description provided for @htp_before_pick.
  ///
  /// In ar, this message translates to:
  /// **'قبل ما تختار السؤال'**
  String get htp_before_pick;

  /// No description provided for @htp_call_friend.
  ///
  /// In ar, this message translates to:
  /// **'كلّم حد يساعدك لمدة دقيقة'**
  String get htp_call_friend;

  /// No description provided for @htp_ambush.
  ///
  /// In ar, this message translates to:
  /// **'لو جاوبت صح، التاني يتخصم منه نفس النقط'**
  String get htp_ambush;

  /// No description provided for @htp_two_answers.
  ///
  /// In ar, this message translates to:
  /// **'قول إجابتين بدل واحدة'**
  String get htp_two_answers;

  /// No description provided for @htp_bench.
  ///
  /// In ar, this message translates to:
  /// **'اختار لاعب من التاني يقعد برة السؤال'**
  String get htp_bench;

  /// No description provided for @htp_bounce_back.
  ///
  /// In ar, this message translates to:
  /// **'للتاني، ولو غلط يتخصم منه'**
  String get htp_bounce_back;

  /// No description provided for @htp_step_1.
  ///
  /// In ar, this message translates to:
  /// **'اختاروا 6 فئات'**
  String get htp_step_1;

  /// No description provided for @htp_step_2.
  ///
  /// In ar, this message translates to:
  /// **'سمّوا الفريقين واختاروا المساعدات'**
  String get htp_step_2;

  /// No description provided for @htp_step_3.
  ///
  /// In ar, this message translates to:
  /// **'الفريق اللي عليه الدور يختار سؤال ويجاوب بالكلام'**
  String get htp_step_3;

  /// No description provided for @htp_step_4.
  ///
  /// In ar, this message translates to:
  /// **'المقدم يكشف الإجابة ويدي النقط للي جاوب صح'**
  String get htp_step_4;

  /// No description provided for @htp_step_5.
  ///
  /// In ar, this message translates to:
  /// **'الدور بيبدّل، واللي يجمع نقط أكتر يكسب'**
  String get htp_step_5;

  /// No description provided for @legal_updated.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: 6 ديسمبر 2026'**
  String get legal_updated;

  /// No description provided for @terms_body.
  ///
  /// In ar, this message translates to:
  /// **'1. مقدمة\nأهلًا بيك في هتلعب. استخدامك للتطبيق معناه إنك موافق على الشروط دي، فاقراها كويس قبل ما تبدأ.\n\n2. الحساب\nلازم تكون البيانات اللي بتسجل بيها صحيحة. انت مسؤول عن كلمة السر بتاعتك وعن أي حاجة بتحصل من حسابك.\n\n3. الجيم المجاني\nكل حساب جديد ليه جيم مجاني واحد بس. عمل أكتر من حساب عشان تاخد جيمات مجانية تانية ممنوع، والحسابات دي ممكن تتقفل.\n\n4. الشراء والرصيد\nالجيمات بتتشري عن طريق App Store أو Google Play، وبتتضاف لرصيدك بعد ما الدفع يتأكد. كل جيم جديد بيتخصم جيم من الرصيد، و«كمّل الجيم» مش بيتخصم.\n\n5. الاسترجاع\nالاسترجاع بيتم عن طريق Apple أو Google وحسب سياساتهم. لو فلوس باقة رجعت، الجيمات بتاعتها بتتشال من رصيدك.\n\n6. المحتوى\nالأسئلة والصور والأصوات والفيديوهات اللي في اللعبة ملك هتلعب أو أصحابها، وممنوع نسخها أو استخدامها بره التطبيق.\n\n7. الاستخدام المقبول\nممنوع استخدام التطبيق في أي حاجة مخالفة للقانون، أو محاولة الوصول لبيانات حد تاني، أو التلاعب بالرصيد.\n\n8. التعديلات\nممكن نعدّل الشروط دي من وقت للتاني، وهنبلّغك جوه التطبيق لو فيه تغيير مهم.\n\n9. التواصل\nلو عندك أي سؤال، تقدر تكلمنا على hatl3abgame@gmail.com.'**
  String get terms_body;

  /// No description provided for @privacy_body.
  ///
  /// In ar, this message translates to:
  /// **'1. البيانات اللي بنجمعها\nالاسم، والإيميل، ورقم التليفون، وتاريخ الميلاد، وأسامي الفرق واللاعبين اللي بتكتبها، وسجل الجيمات والمشتريات.\n\n2. بنستخدمها في إيه\nعشان نشغّل حسابك، ونحفظ رصيدك وجيماتك، ونمنع تكرار الأسئلة، ونبعتلك كود «نسيت كلمة السر».\n\n3. الدفع\nالدفع كله بيتم عن طريق Apple وGoogle. إحنا مش بنشوف ولا بنحفظ أي بيانات كارت.\n\n4. مشاركة البيانات\nمش بنبيع بياناتك لأي حد. بنستخدم خدمات بتساعدنا نشغّل التطبيق (زي السيرفر وإرسال الإيميلات)، وبيلتزموا بحماية البيانات.\n\n5. حفظ البيانات\nبياناتك بتفضل محفوظة طول ما حسابك موجود. لما تمسح حسابك، كل بياناتك بتتمسح، ما عدا سجل المشتريات من غير اسمك، عشان القانون والمتاجر بيطلبوه.\n\n6. الأطفال\nالتطبيق للعيلة كلها، بس إنشاء الحساب والشراء مسؤولية الشخص الكبير اللي عامل الحساب.\n\n7. حقوقك\nتقدر تعدّل بياناتك أو تمسح حسابك في أي وقت من الإعدادات، أو تطلب نسخة من بياناتك.\n\n8. التواصل\nلو عندك أي سؤال عن خصوصيتك، كلمنا على privacy@hatl3ab.com.'**
  String get privacy_body;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get account;

  /// No description provided for @sign_in.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get sign_in;

  /// No description provided for @log_out.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get log_out;

  /// No description provided for @guest_label.
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get guest_label;

  /// No description provided for @coming_soon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get coming_soon;

  /// No description provided for @categories.
  ///
  /// In ar, this message translates to:
  /// **'الفئات'**
  String get categories;

  /// No description provided for @no_categories.
  ///
  /// In ar, this message translates to:
  /// **'مفيش فئات لسه'**
  String get no_categories;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني'**
  String get retry;

  /// No description provided for @error_title.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة'**
  String get error_title;

  /// No description provided for @no_internet_title.
  ///
  /// In ar, this message translates to:
  /// **'النت فصل!'**
  String get no_internet_title;

  /// No description provided for @no_internet_body.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد من الواي فاي أو الداتا وجرّب تاني. لو كان فيه جيم شغال، متحفظ على موبايلك.'**
  String get no_internet_body;

  /// No description provided for @loading_categories.
  ///
  /// In ar, this message translates to:
  /// **'بنحضّر الفئات...'**
  String get loading_categories;

  /// No description provided for @game_saved.
  ///
  /// In ar, this message translates to:
  /// **'اتحفظ الجيم، كمّلوه وقت ما تحبوا'**
  String get game_saved;

  /// No description provided for @board_offline.
  ///
  /// In ar, this message translates to:
  /// **'النت فصل. كمّلوا لعب عادي، والجيم بيتحفظ على الموبايل'**
  String get board_offline;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get ok;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @error_network.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد من الإنترنت وحاول تاني'**
  String get error_network;

  /// No description provided for @error_server.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة عندنا، حاول تاني'**
  String get error_server;

  /// No description provided for @error_unauthorized.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة، سجل دخول تاني'**
  String get error_unauthorized;

  /// No description provided for @error_unknown.
  ///
  /// In ar, this message translates to:
  /// **'حصل خطأ غير متوقع، حاول تاني'**
  String get error_unknown;

  /// No description provided for @error_backend_insufficient_balance.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك من الجيمات خلص. اشتري باقة عشان تلعب'**
  String get error_backend_insufficient_balance;

  /// No description provided for @error_backend_category_exhausted.
  ///
  /// In ar, this message translates to:
  /// **'لعبت كل أسئلة فئة من دول. اختار فئة تانية'**
  String get error_backend_category_exhausted;

  /// No description provided for @error_backend_not_enough_questions.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أسئلة كفاية في فئة من دول دلوقتي. اختار فئة تانية'**
  String get error_backend_not_enough_questions;

  /// No description provided for @error_backend_invalid_categories.
  ///
  /// In ar, this message translates to:
  /// **'اختار 6 فئات مختلفة'**
  String get error_backend_invalid_categories;

  /// No description provided for @error_backend_invalid_game_name.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم للجيم'**
  String get error_backend_invalid_game_name;

  /// No description provided for @error_backend_invalid_team_name.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم لكل فريق'**
  String get error_backend_invalid_team_name;

  /// No description provided for @error_backend_invalid_helpers.
  ///
  /// In ar, this message translates to:
  /// **'كل فريق يختار 3 وسائل مساعدة مختلفة'**
  String get error_backend_invalid_helpers;

  /// No description provided for @error_backend_invalid_helper_usage.
  ///
  /// In ar, this message translates to:
  /// **'وسيلة المساعدة دي مينفعش تتستخدم دلوقتي'**
  String get error_backend_invalid_helper_usage;

  /// No description provided for @error_backend_invalid_replay.
  ///
  /// In ar, this message translates to:
  /// **'الجيم ده مينفعش يتلعب تاني'**
  String get error_backend_invalid_replay;

  /// No description provided for @error_backend_game_not_found.
  ///
  /// In ar, this message translates to:
  /// **'الجيم ده مش موجود'**
  String get error_backend_game_not_found;

  /// No description provided for @error_backend_game_finished.
  ///
  /// In ar, this message translates to:
  /// **'الجيم ده خلص خلاص'**
  String get error_backend_game_finished;

  /// No description provided for @error_backend_preview_not_found.
  ///
  /// In ar, this message translates to:
  /// **'مفيش سؤال تجريبي للفئة دي لسه'**
  String get error_backend_preview_not_found;

  /// No description provided for @error_backend_forbidden.
  ///
  /// In ar, this message translates to:
  /// **'مش مسموحلك تعمل كده'**
  String get error_backend_forbidden;

  /// No description provided for @error_backend_terms_not_accepted.
  ///
  /// In ar, this message translates to:
  /// **'لازم توافق على الشروط عشان تكمل'**
  String get error_backend_terms_not_accepted;

  /// No description provided for @error_backend_invalid_birth_date.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تاريخ ميلاد صحيح'**
  String get error_backend_invalid_birth_date;

  /// No description provided for @error_backend_phone_taken.
  ///
  /// In ar, this message translates to:
  /// **'رقم التليفون ده متسجل قبل كده'**
  String get error_backend_phone_taken;

  /// No description provided for @error_backend_invalid_phone.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم تليفون صحيح'**
  String get error_backend_invalid_phone;

  /// No description provided for @error_backend_invalid_name.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك الأول واسم العيلة (لحد 50 حرف لكل واحد)'**
  String get error_backend_invalid_name;

  /// No description provided for @error_backend_purchase_pending.
  ///
  /// In ar, this message translates to:
  /// **'الدفع لسه بيتأكد. الجيمات هتتضاف أول ما يكمل'**
  String get error_backend_purchase_pending;

  /// No description provided for @error_backend_purchase_canceled.
  ///
  /// In ar, this message translates to:
  /// **'الدفع اتلغى، ومفيش جيمات اتضافت'**
  String get error_backend_purchase_canceled;

  /// No description provided for @error_backend_purchase_refunded.
  ///
  /// In ar, this message translates to:
  /// **'الشراء ده اترجعت فلوسه'**
  String get error_backend_purchase_refunded;

  /// No description provided for @error_backend_purchase_not_found.
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نتأكد من الشراء من المتجر لسه. جرّب تاني بعد دقيقة'**
  String get error_backend_purchase_not_found;

  /// No description provided for @error_backend_purchase_wrong_user.
  ///
  /// In ar, this message translates to:
  /// **'الشراء ده بتاع حساب تاني'**
  String get error_backend_purchase_wrong_user;

  /// No description provided for @error_backend_wrong_app.
  ///
  /// In ar, this message translates to:
  /// **'الشراء ده مش للعبة دي'**
  String get error_backend_wrong_app;

  /// No description provided for @error_backend_unknown_product.
  ///
  /// In ar, this message translates to:
  /// **'الباقة دي مش متاحة دلوقتي'**
  String get error_backend_unknown_product;

  /// No description provided for @error_backend_store_unavailable.
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نوصل للمتجر. فلوسك في أمان، جرّب تاني كمان شوية'**
  String get error_backend_store_unavailable;

  /// No description provided for @error_backend_store_not_available.
  ///
  /// In ar, this message translates to:
  /// **'المتجر مش متاح على الجهاز ده'**
  String get error_backend_store_not_available;

  /// No description provided for @error_backend_invalid_credentials.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل أو كلمة السر غلط'**
  String get error_backend_invalid_credentials;

  /// No description provided for @error_backend_email_taken.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل ده متسجل قبل كده. سجّل دخول'**
  String get error_backend_email_taken;

  /// No description provided for @error_backend_weak_password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر لازم تكون 8 حروف على الأقل، وفيها حروف وأرقام'**
  String get error_backend_weak_password;

  /// No description provided for @error_backend_invalid_email.
  ///
  /// In ar, this message translates to:
  /// **'اكتب إيميل صحيح'**
  String get error_backend_invalid_email;

  /// No description provided for @error_backend_rate_limited.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كتير. استنى دقيقة وحاول تاني'**
  String get error_backend_rate_limited;

  /// No description provided for @error_backend_invalid_reset_code.
  ///
  /// In ar, this message translates to:
  /// **'الكود غلط أو انتهى. اطلب كود جديد'**
  String get error_backend_invalid_reset_code;

  /// No description provided for @error_backend_same_password.
  ///
  /// In ar, this message translates to:
  /// **'اختار كلمة سر غير القديمة'**
  String get error_backend_same_password;

  /// No description provided for @error_backend_sign_up_failed.
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نعمل الحساب. راجع بياناتك وحاول تاني'**
  String get error_backend_sign_up_failed;

  /// No description provided for @error_backend_negative_score_not_allowed.
  ///
  /// In ar, this message translates to:
  /// **'النقط مينفعش تنزل تحت الصفر'**
  String get error_backend_negative_score_not_allowed;

  /// No description provided for @error_backend_room_not_found.
  ///
  /// In ar, this message translates to:
  /// **'الأوضة دي مش موجودة. اتأكد من الكود'**
  String get error_backend_room_not_found;

  /// No description provided for @error_backend_room_full.
  ///
  /// In ar, this message translates to:
  /// **'الأوضة اتملت (12 لاعب)'**
  String get error_backend_room_full;

  /// No description provided for @error_backend_team_full.
  ///
  /// In ar, this message translates to:
  /// **'الفريق ده اتملى (6 لاعبين). اختار الفريق التاني'**
  String get error_backend_team_full;

  /// No description provided for @error_backend_room_not_in_lobby.
  ///
  /// In ar, this message translates to:
  /// **'الجيم بدأ خلاص، ومينفعش تعمل كده دلوقتي'**
  String get error_backend_room_not_in_lobby;

  /// No description provided for @error_backend_room_teams_incomplete.
  ///
  /// In ar, this message translates to:
  /// **'لازم يبقى في كل فريق لاعب على الأقل'**
  String get error_backend_room_teams_incomplete;

  /// No description provided for @error_backend_room_code_unavailable.
  ///
  /// In ar, this message translates to:
  /// **'معرفناش نعمل أوضة دلوقتي، حاول تاني'**
  String get error_backend_room_code_unavailable;

  /// No description provided for @error_backend_room_game.
  ///
  /// In ar, this message translates to:
  /// **'الجيم ده أونلاين، افتحه من الأوضة'**
  String get error_backend_room_game;

  /// No description provided for @error_backend_room_not_playing.
  ///
  /// In ar, this message translates to:
  /// **'الجيم مش شغال دلوقتي'**
  String get error_backend_room_not_playing;

  /// No description provided for @error_backend_room_kicked.
  ///
  /// In ar, this message translates to:
  /// **'صاحب الأوضة طلّعك منها، ومش هتقدر تدخلها تاني'**
  String get error_backend_room_kicked;

  /// No description provided for @error_backend_acting_not_online.
  ///
  /// In ar, this message translates to:
  /// **'فئات التمثيل مش بتتلعب أونلاين. اختار فئة تانية'**
  String get error_backend_acting_not_online;

  /// No description provided for @error_backend_room_not_finished.
  ///
  /// In ar, this message translates to:
  /// **'الجيم لسه ما خلصش'**
  String get error_backend_room_not_finished;

  /// No description provided for @error_backend_question_open.
  ///
  /// In ar, this message translates to:
  /// **'في سؤال مفتوح لسه'**
  String get error_backend_question_open;

  /// No description provided for @error_backend_no_open_question.
  ///
  /// In ar, this message translates to:
  /// **'مفيش سؤال مفتوح دلوقتي'**
  String get error_backend_no_open_question;

  /// No description provided for @error_backend_cell_closed.
  ///
  /// In ar, this message translates to:
  /// **'الخانة دي اتلعبت خلاص'**
  String get error_backend_cell_closed;

  /// No description provided for @error_backend_answers_closed.
  ///
  /// In ar, this message translates to:
  /// **'الإجابة اتكشفت خلاص'**
  String get error_backend_answers_closed;

  /// No description provided for @error_backend_invalid_answers.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الإجابة (لحد 200 حرف)'**
  String get error_backend_invalid_answers;

  /// No description provided for @error_backend_not_revealed.
  ///
  /// In ar, this message translates to:
  /// **'استنى الإجابة تتكشف الأول'**
  String get error_backend_not_revealed;

  /// No description provided for @error_backend_invalid_verdict.
  ///
  /// In ar, this message translates to:
  /// **'مينفعش تدّي النقط للفريق ده في السؤال ده'**
  String get error_backend_invalid_verdict;

  /// No description provided for @create_game_title.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء لعبة جديدة'**
  String get create_game_title;

  /// No description provided for @pick_categories_title.
  ///
  /// In ar, this message translates to:
  /// **'اختار الفئات'**
  String get pick_categories_title;

  /// No description provided for @pick_categories_subtitle.
  ///
  /// In ar, this message translates to:
  /// **'{perTeam} لفريقك و{perTeam} للفريق التاني ({total} فئات)'**
  String pick_categories_subtitle(int perTeam, int total);

  /// No description provided for @search_categories_hint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الفئة...'**
  String get search_categories_hint;

  /// No description provided for @random_fill.
  ///
  /// In ar, this message translates to:
  /// **'عشوائي'**
  String get random_fill;

  /// No description provided for @selected_count.
  ///
  /// In ar, this message translates to:
  /// **'المختار {selected}/{total}'**
  String selected_count(int selected, int total);

  /// No description provided for @games_left_badge.
  ///
  /// In ar, this message translates to:
  /// **'فاضل {count}'**
  String games_left_badge(int count);

  /// No description provided for @no_games_left.
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get no_games_left;

  /// No description provided for @no_matching_categories.
  ///
  /// In ar, this message translates to:
  /// **'مفيش فئات مطابقة للبحث'**
  String get no_matching_categories;

  /// No description provided for @category_info_title.
  ///
  /// In ar, this message translates to:
  /// **'عن الفئة'**
  String get category_info_title;

  /// No description provided for @game_and_teams_title.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللعبة والفرق'**
  String get game_and_teams_title;

  /// No description provided for @game_name_label.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللعبة'**
  String get game_name_label;

  /// No description provided for @game_name_hint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: سهرة الخميس'**
  String get game_name_hint;

  /// No description provided for @team_a_label.
  ///
  /// In ar, this message translates to:
  /// **'الفريق الأول'**
  String get team_a_label;

  /// No description provided for @team_b_label.
  ///
  /// In ar, this message translates to:
  /// **'الفريق التاني'**
  String get team_b_label;

  /// No description provided for @required_field.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get required_field;

  /// No description provided for @helpers_section_title.
  ///
  /// In ar, this message translates to:
  /// **'وسائل المساعدة'**
  String get helpers_section_title;

  /// No description provided for @helpers_pick_hint.
  ///
  /// In ar, this message translates to:
  /// **'اختار {count} من {total} لكل فريق'**
  String helpers_pick_hint(int count, int total);

  /// No description provided for @helper_call_friend_name.
  ///
  /// In ar, this message translates to:
  /// **'كلّم صاحبك'**
  String get helper_call_friend_name;

  /// No description provided for @helper_call_friend_desc.
  ///
  /// In ar, this message translates to:
  /// **'عدّاد {seconds} ثانية للتواصل مع صديق'**
  String helper_call_friend_desc(int seconds);

  /// No description provided for @helper_ambush_name.
  ///
  /// In ar, this message translates to:
  /// **'الكمين'**
  String get helper_ambush_name;

  /// No description provided for @helper_ambush_desc.
  ///
  /// In ar, this message translates to:
  /// **'فعّله من اللوحة قبل ما تختار: لو فريقك أخد النقط، الفريق التاني يتخصم منه نفس النقط'**
  String get helper_ambush_desc;

  /// No description provided for @helper_two_answers_name.
  ///
  /// In ar, this message translates to:
  /// **'إجابتين'**
  String get helper_two_answers_name;

  /// No description provided for @helper_two_answers_desc.
  ///
  /// In ar, this message translates to:
  /// **'الفريق يحاول إجابتين على نفس السؤال'**
  String get helper_two_answers_desc;

  /// No description provided for @helper_bench_player_name.
  ///
  /// In ar, this message translates to:
  /// **'اقعد على جنب'**
  String get helper_bench_player_name;

  /// No description provided for @helper_bench_player_tile.
  ///
  /// In ar, this message translates to:
  /// **'على جنب'**
  String get helper_bench_player_tile;

  /// No description provided for @helper_bench_player_desc.
  ///
  /// In ar, this message translates to:
  /// **'استبعاد لاعب من الفريق التاني في السؤال ده'**
  String get helper_bench_player_desc;

  /// No description provided for @helper_bounce_back_name.
  ///
  /// In ar, this message translates to:
  /// **'ردّها عليهم'**
  String get helper_bounce_back_name;

  /// No description provided for @helper_bounce_back_desc.
  ///
  /// In ar, this message translates to:
  /// **'حوّل السؤال للفريق التاني (يكسب أو يخسر النقط)'**
  String get helper_bounce_back_desc;

  /// No description provided for @split_teams_title.
  ///
  /// In ar, this message translates to:
  /// **'قسّملي الفرق'**
  String get split_teams_title;

  /// No description provided for @split_teams_subtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختياري — وزّع اللاعبين عشوائياً على الفريقين'**
  String get split_teams_subtitle;

  /// No description provided for @players_count_label.
  ///
  /// In ar, this message translates to:
  /// **'عدد اللاعبين'**
  String get players_count_label;

  /// No description provided for @player_n_hint.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللاعب {number}'**
  String player_n_hint(int number);

  /// No description provided for @split_now_button.
  ///
  /// In ar, this message translates to:
  /// **'قسّم'**
  String get split_now_button;

  /// No description provided for @split_result_title.
  ///
  /// In ar, this message translates to:
  /// **'توزيعة الفرق'**
  String get split_result_title;

  /// No description provided for @split_need_more_players.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمين على الأقل عشان نقسّم الفرق'**
  String get split_need_more_players;

  /// No description provided for @split_need_all_names.
  ///
  /// In ar, this message translates to:
  /// **'اكتب أسامي كل اللاعبين، أو قلّل العدد'**
  String get split_need_all_names;

  /// No description provided for @start_game_button.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ اللعبة'**
  String get start_game_button;

  /// No description provided for @login_sheet_title.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخول عشان تبدأ'**
  String get login_sheet_title;

  /// No description provided for @login_sheet_subtitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل سريع أوفلاين لحفظ ألعابك على جهازك'**
  String get login_sheet_subtitle;

  /// No description provided for @login_google.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة باستخدام Google'**
  String get login_google;

  /// No description provided for @login_apple.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة باستخدام Apple'**
  String get login_apple;

  /// No description provided for @login_continue_guest.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get login_continue_guest;

  /// No description provided for @board_placeholder_title.
  ///
  /// In ar, this message translates to:
  /// **'لوحة اللعبة'**
  String get board_placeholder_title;

  /// No description provided for @gate_ribbon.
  ///
  /// In ar, this message translates to:
  /// **'أول جيم مجاني'**
  String get gate_ribbon;

  /// No description provided for @gate_title.
  ///
  /// In ar, this message translates to:
  /// **'جيمك الأول عليه هدية!'**
  String get gate_title;

  /// No description provided for @gate_body.
  ///
  /// In ar, this message translates to:
  /// **'سجّل في دقيقة، ونحفظلك جيماتك ورصيدك على أي موبايل.'**
  String get gate_body;

  /// No description provided for @gate_sign_up.
  ///
  /// In ar, this message translates to:
  /// **'يلا نسجّل'**
  String get gate_sign_up;

  /// No description provided for @gate_have_account.
  ///
  /// In ar, this message translates to:
  /// **'عندي حساب'**
  String get gate_have_account;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'اقفل'**
  String get close;

  /// No description provided for @signup_step.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String signup_step(int step, int total);

  /// No description provided for @signup_name_title.
  ///
  /// In ar, this message translates to:
  /// **'اسمك إيه يا بطل؟'**
  String get signup_name_title;

  /// No description provided for @signup_name_body.
  ///
  /// In ar, this message translates to:
  /// **'عشان نناديك باسمك في اللعب'**
  String get signup_name_body;

  /// No description provided for @first_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الأول'**
  String get first_name;

  /// No description provided for @last_name.
  ///
  /// In ar, this message translates to:
  /// **'اسم العائلة'**
  String get last_name;

  /// No description provided for @name_invalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك واسم العيلة، لحد 50 حرف لكل واحد'**
  String get name_invalid;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @signup_contact_title.
  ///
  /// In ar, this message translates to:
  /// **'إزاي نوصلك؟'**
  String get signup_contact_title;

  /// No description provided for @signup_contact_body.
  ///
  /// In ar, this message translates to:
  /// **'عشان نرجّعلك حسابك لو نسيته'**
  String get signup_contact_body;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'رقم التليفون'**
  String get phone;

  /// No description provided for @email_invalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الإيميل كامل، زي name@email.com'**
  String get email_invalid;

  /// No description provided for @email_taken.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل ده عليه حساب'**
  String get email_taken;

  /// No description provided for @email_taken_sign_in.
  ///
  /// In ar, this message translates to:
  /// **'ادخل بالإيميل ده'**
  String get email_taken_sign_in;

  /// No description provided for @phone_invalid.
  ///
  /// In ar, this message translates to:
  /// **'الرقم ناقص، اتأكد منه'**
  String get phone_invalid;

  /// No description provided for @country_title.
  ///
  /// In ar, this message translates to:
  /// **'اختار البلد'**
  String get country_title;

  /// No description provided for @country_search.
  ///
  /// In ar, this message translates to:
  /// **'دوّر على بلد...'**
  String get country_search;

  /// No description provided for @country_pick.
  ///
  /// In ar, this message translates to:
  /// **'اختار كود البلد'**
  String get country_pick;

  /// No description provided for @signup_birthday_title.
  ///
  /// In ar, this message translates to:
  /// **'عيد ميلادك امتى؟ عشان نحتفل معاك'**
  String get signup_birthday_title;

  /// No description provided for @signup_birthday_body.
  ///
  /// In ar, this message translates to:
  /// **'اكتبه بإيدك أو دوس على الكالندر'**
  String get signup_birthday_body;

  /// No description provided for @birthday.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get birthday;

  /// No description provided for @birthday_invalid.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ ده مش مظبوط، اكتبه يوم / شهر / سنة'**
  String get birthday_invalid;

  /// No description provided for @birthday_picker_title.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ ميلادك'**
  String get birthday_picker_title;

  /// No description provided for @birthday_picker_hint.
  ///
  /// In ar, this message translates to:
  /// **'أو اكتب التاريخ بإيدك في الخانة'**
  String get birthday_picker_hint;

  /// No description provided for @birthday_open_picker.
  ///
  /// In ar, this message translates to:
  /// **'افتح الكالندر'**
  String get birthday_open_picker;

  /// 12 month names, comma separated, January first
  ///
  /// In ar, this message translates to:
  /// **'يناير,فبراير,مارس,أبريل,مايو,يونيو,يوليو,أغسطس,سبتمبر,أكتوبر,نوفمبر,ديسمبر'**
  String get months;

  /// No description provided for @signup_password_title.
  ///
  /// In ar, this message translates to:
  /// **'آخر خطوة! اختار كلمة سر'**
  String get signup_password_title;

  /// No description provided for @password_rule.
  ///
  /// In ar, this message translates to:
  /// **'8 حروف على الأقل، وفيها حروف وأرقام'**
  String get password_rule;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get password;

  /// No description provided for @password_confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة السر'**
  String get password_confirm;

  /// No description provided for @password_confirm_hint.
  ///
  /// In ar, this message translates to:
  /// **'أكّد كلمة السر'**
  String get password_confirm_hint;

  /// No description provided for @password_mismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتين السر مش زي بعض'**
  String get password_mismatch;

  /// No description provided for @password_show.
  ///
  /// In ar, this message translates to:
  /// **'اظهر كلمة السر'**
  String get password_show;

  /// No description provided for @password_hide.
  ///
  /// In ar, this message translates to:
  /// **'اخفي كلمة السر'**
  String get password_hide;

  /// No description provided for @terms_agree.
  ///
  /// In ar, this message translates to:
  /// **'موافق على'**
  String get terms_agree;

  /// No description provided for @signup_submit.
  ///
  /// In ar, this message translates to:
  /// **'افتح جيمي المجاني'**
  String get signup_submit;

  /// No description provided for @welcome_title.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا يا {name}!'**
  String welcome_title(String name);

  /// No description provided for @welcome_body.
  ///
  /// In ar, this message translates to:
  /// **'جيمك المجاني اتفتح. جمّع الفريقين ويلا نلعب!'**
  String get welcome_body;

  /// No description provided for @welcome_action.
  ///
  /// In ar, this message translates to:
  /// **'يلا على الملعب'**
  String get welcome_action;

  /// No description provided for @signin_title.
  ///
  /// In ar, this message translates to:
  /// **'رجعت يا بطل!'**
  String get signin_title;

  /// No description provided for @signin_body.
  ///
  /// In ar, this message translates to:
  /// **'ادخل وكمّل جيماتك من مكان ما وقفت'**
  String get signin_body;

  /// No description provided for @signin_wrong_title.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني يا بطل!'**
  String get signin_wrong_title;

  /// No description provided for @signin_wrong_body.
  ///
  /// In ar, this message translates to:
  /// **'اتأكد من الإيميل وكلمة السر'**
  String get signin_wrong_body;

  /// No description provided for @signin_wrong.
  ///
  /// In ar, this message translates to:
  /// **'إجابة غلط! الإيميل أو كلمة السر مش مظبوطين'**
  String get signin_wrong;

  /// No description provided for @forgot_password.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟'**
  String get forgot_password;

  /// No description provided for @signin_action.
  ///
  /// In ar, this message translates to:
  /// **'ادخل الملعب'**
  String get signin_action;

  /// No description provided for @no_account.
  ///
  /// In ar, this message translates to:
  /// **'معندكش حساب؟'**
  String get no_account;

  /// No description provided for @sign_up.
  ///
  /// In ar, this message translates to:
  /// **'سجّل'**
  String get sign_up;

  /// No description provided for @reset_email_title.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟ ولا يهمك'**
  String get reset_email_title;

  /// No description provided for @reset_email_body.
  ///
  /// In ar, this message translates to:
  /// **'هنبعتلك كود على إيميلك'**
  String get reset_email_body;

  /// No description provided for @reset_email_hint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب إيميلك، وهنبعتلك كود من 6 أرقام تغيّر بيه كلمة السر.'**
  String get reset_email_hint;

  /// No description provided for @reset_send.
  ///
  /// In ar, this message translates to:
  /// **'ابعت الكود'**
  String get reset_send;

  /// No description provided for @code_title.
  ///
  /// In ar, this message translates to:
  /// **'شوف إيميلك!'**
  String get code_title;

  /// No description provided for @code_body.
  ///
  /// In ar, this message translates to:
  /// **'لو الإيميل متسجل، هيوصلك كود من 6 أرقام'**
  String get code_body;

  /// No description provided for @code_hint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكود اللي وصلك على {email}'**
  String code_hint(String email);

  /// No description provided for @code_digit.
  ///
  /// In ar, this message translates to:
  /// **'رقم {index} من الكود'**
  String code_digit(int index);

  /// No description provided for @code_wrong.
  ///
  /// In ar, this message translates to:
  /// **'الكود ده غلط، صلّحه وجرّب تاني'**
  String get code_wrong;

  /// No description provided for @code_expired_title.
  ///
  /// In ar, this message translates to:
  /// **'الكود خلص وقته'**
  String get code_expired_title;

  /// No description provided for @code_expired_body.
  ///
  /// In ar, this message translates to:
  /// **'الكود بيفضل شغال ساعة بس'**
  String get code_expired_body;

  /// No description provided for @code_expired.
  ///
  /// In ar, this message translates to:
  /// **'الكود ده انتهى، اطلب كود جديد'**
  String get code_expired;

  /// No description provided for @code_not_arrived.
  ///
  /// In ar, this message translates to:
  /// **'الكود مش واصل؟'**
  String get code_not_arrived;

  /// No description provided for @code_resend.
  ///
  /// In ar, this message translates to:
  /// **'ابعت كود جديد'**
  String get code_resend;

  /// No description provided for @code_resend_in.
  ///
  /// In ar, this message translates to:
  /// **'ابعت كود جديد بعد {time}'**
  String code_resend_in(String time);

  /// No description provided for @code_sent.
  ///
  /// In ar, this message translates to:
  /// **'بعتنا كود جديد على {email}'**
  String code_sent(String email);

  /// No description provided for @new_password_title.
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر جديدة، وارجع للعب'**
  String get new_password_title;

  /// No description provided for @new_password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الجديدة'**
  String get new_password;

  /// No description provided for @new_password_save.
  ///
  /// In ar, this message translates to:
  /// **'احفظ وادخل الملعب'**
  String get new_password_save;

  /// No description provided for @cg_pick_title.
  ///
  /// In ar, this message translates to:
  /// **'اختار {count} فئات'**
  String cg_pick_title(int count);

  /// No description provided for @cg_step.
  ///
  /// In ar, this message translates to:
  /// **'{step} من {total}'**
  String cg_step(int step, int total);

  /// No description provided for @cg_search.
  ///
  /// In ar, this message translates to:
  /// **'دوّر على فئة...'**
  String get cg_search;

  /// No description provided for @cg_section_count.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فئة واحدة} =2{فئتين} few{{count} فئات} other{{count} فئة}}'**
  String cg_section_count(int count);

  /// No description provided for @cg_left.
  ///
  /// In ar, this message translates to:
  /// **'باقي {count}'**
  String cg_left(int count);

  /// No description provided for @cg_try.
  ///
  /// In ar, this message translates to:
  /// **'جرّب'**
  String get cg_try;

  /// No description provided for @cg_slot_empty.
  ///
  /// In ar, this message translates to:
  /// **'مكان فاضي'**
  String get cg_slot_empty;

  /// No description provided for @cg_remove.
  ///
  /// In ar, this message translates to:
  /// **'شيل {name}'**
  String cg_remove(String name);

  /// No description provided for @cg_collapse.
  ///
  /// In ar, this message translates to:
  /// **'اقفل القسم'**
  String get cg_collapse;

  /// No description provided for @cg_expand.
  ///
  /// In ar, this message translates to:
  /// **'افتح القسم'**
  String get cg_expand;

  /// No description provided for @trial_chip.
  ///
  /// In ar, this message translates to:
  /// **'سؤال تجريبي'**
  String get trial_chip;

  /// No description provided for @trial_note.
  ///
  /// In ar, this message translates to:
  /// **'السؤال ده عشان تشوف الفئة بس، ومش بيتحسب من الجيم'**
  String get trial_note;

  /// No description provided for @trial_reveal.
  ///
  /// In ar, this message translates to:
  /// **'اظهر الإجابة'**
  String get trial_reveal;

  /// No description provided for @trial_answer.
  ///
  /// In ar, this message translates to:
  /// **'الإجابة:'**
  String get trial_answer;

  /// No description provided for @trial_pick.
  ///
  /// In ar, this message translates to:
  /// **'اختار الفئة دي'**
  String get trial_pick;

  /// No description provided for @trial_unpick.
  ///
  /// In ar, this message translates to:
  /// **'شيل الفئة دي'**
  String get trial_unpick;

  /// No description provided for @cg_teams_title.
  ///
  /// In ar, this message translates to:
  /// **'الفرق والمساعدات'**
  String get cg_teams_title;

  /// No description provided for @cg_game_name.
  ///
  /// In ar, this message translates to:
  /// **'اسم الجيم'**
  String get cg_game_name;

  /// No description provided for @cg_game_default.
  ///
  /// In ar, this message translates to:
  /// **'جيم {day}'**
  String cg_game_default(String day);

  /// 7 day names, comma separated, Monday first
  ///
  /// In ar, this message translates to:
  /// **'الاتنين,التلات,الأربع,الخميس,الجمعة,السبت,الحد'**
  String get weekdays;

  /// No description provided for @cg_helpers_count.
  ///
  /// In ar, this message translates to:
  /// **'اختار {count} من {total}'**
  String cg_helpers_count(int count, int total);

  /// No description provided for @cg_start.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ اللعب'**
  String get cg_start;

  /// No description provided for @split_body.
  ///
  /// In ar, this message translates to:
  /// **'اكتب أسامي اللاعبين ونقسّمهم عشوائي'**
  String get split_body;

  /// No description provided for @split_names.
  ///
  /// In ar, this message translates to:
  /// **'أسامي اللاعبين'**
  String get split_names;

  /// No description provided for @split_player.
  ///
  /// In ar, this message translates to:
  /// **'لاعب {number}'**
  String split_player(int number);

  /// No description provided for @split_action.
  ///
  /// In ar, this message translates to:
  /// **'قسّم الفرق'**
  String get split_action;

  /// No description provided for @split_agree.
  ///
  /// In ar, this message translates to:
  /// **'اتفقنا'**
  String get split_agree;

  /// No description provided for @split_again.
  ///
  /// In ar, this message translates to:
  /// **'قسّم تاني'**
  String get split_again;

  /// No description provided for @decrease.
  ///
  /// In ar, this message translates to:
  /// **'قلّل'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In ar, this message translates to:
  /// **'زوّد'**
  String get increase;

  /// No description provided for @no_balance_title.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك خلص'**
  String get no_balance_title;

  /// No description provided for @no_balance_body.
  ///
  /// In ar, this message translates to:
  /// **'اشحن رصيدك من الباقات وارجع كمّل الجيم'**
  String get no_balance_body;

  /// No description provided for @game_end.
  ///
  /// In ar, this message translates to:
  /// **'أنهي الجيم'**
  String get game_end;

  /// No description provided for @game_end_title.
  ///
  /// In ar, this message translates to:
  /// **'تنهي الجيم؟'**
  String get game_end_title;

  /// No description provided for @game_end_body.
  ///
  /// In ar, this message translates to:
  /// **'هنحسب النتيجة دلوقتي ونعلن الفايز.'**
  String get game_end_body;

  /// No description provided for @game_exit.
  ///
  /// In ar, this message translates to:
  /// **'اخرج'**
  String get game_exit;

  /// No description provided for @game_exit_title.
  ///
  /// In ar, this message translates to:
  /// **'تخرج من الجيم؟'**
  String get game_exit_title;

  /// No description provided for @game_exit_body.
  ///
  /// In ar, this message translates to:
  /// **'الجيم هيتحفظ زي ما هو، وتقدر تكمّله من الرئيسية في أي وقت.'**
  String get game_exit_body;

  /// No description provided for @game_keep_playing.
  ///
  /// In ar, this message translates to:
  /// **'كمّل اللعب'**
  String get game_keep_playing;

  /// No description provided for @game_vs.
  ///
  /// In ar, this message translates to:
  /// **'VS'**
  String get game_vs;

  /// No description provided for @game_score_minus.
  ///
  /// In ar, this message translates to:
  /// **'نقّص نقط {team}'**
  String game_score_minus(String team);

  /// No description provided for @game_score_plus.
  ///
  /// In ar, this message translates to:
  /// **'زوّد نقط {team}'**
  String game_score_plus(String team);

  /// No description provided for @game_score.
  ///
  /// In ar, this message translates to:
  /// **'{team}: {score}'**
  String game_score(String team, int score);

  /// No description provided for @game_helper_used.
  ///
  /// In ar, this message translates to:
  /// **'{name}، اتستخدمت'**
  String game_helper_used(String name);

  /// No description provided for @game_ambush_arm.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الكمين'**
  String get game_ambush_arm;

  /// No description provided for @game_cell.
  ///
  /// In ar, this message translates to:
  /// **'{category} {points}'**
  String game_cell(String category, int points);

  /// No description provided for @game_helpers_of.
  ///
  /// In ar, this message translates to:
  /// **'مساعدات {team}'**
  String game_helpers_of(String team);

  /// No description provided for @game_answer.
  ///
  /// In ar, this message translates to:
  /// **'الإجابة'**
  String get game_answer;

  /// No description provided for @game_bench_named.
  ///
  /// In ar, this message translates to:
  /// **'{name} من {team} قاعد على جنب في السؤال ده'**
  String game_bench_named(String name, String team);

  /// No description provided for @game_bench_any.
  ///
  /// In ar, this message translates to:
  /// **'لاعب من {team} يقعد على جنب في السؤال ده'**
  String game_bench_any(String team);

  /// No description provided for @game_bounce_banner.
  ///
  /// In ar, this message translates to:
  /// **'«ردّها عليهم»: {team} بيجاوب'**
  String game_bounce_banner(String team);

  /// No description provided for @game_ambush_banner.
  ///
  /// In ar, this message translates to:
  /// **'الكمين: لو {team} جاوب صح، {other} يخسر {points}'**
  String game_ambush_banner(String team, String other, int points);

  /// No description provided for @game_two_answers_banner.
  ///
  /// In ar, this message translates to:
  /// **'إجابتين: {team} يقدر يجاوب مرتين'**
  String game_two_answers_banner(String team);

  /// No description provided for @acting_chip.
  ///
  /// In ar, this message translates to:
  /// **'تمثيل'**
  String get acting_chip;

  /// No description provided for @acting_title.
  ///
  /// In ar, this message translates to:
  /// **'تعالى يا ممثل!'**
  String get acting_title;

  /// No description provided for @acting_body.
  ///
  /// In ar, this message translates to:
  /// **'امسح الكود بموبايلك، والكلمة هتظهر لك لوحدك'**
  String get acting_body;

  /// No description provided for @acting_ready.
  ///
  /// In ar, this message translates to:
  /// **'الممثل شاف الكلمة'**
  String get acting_ready;

  /// No description provided for @acting_go_title.
  ///
  /// In ar, this message translates to:
  /// **'الممثل شاف الكلمة. يلا!'**
  String get acting_go_title;

  /// No description provided for @acting_go_body.
  ///
  /// In ar, this message translates to:
  /// **'من غير كلام ولا كتابة... إشارات وبس'**
  String get acting_go_body;

  /// No description provided for @media_play.
  ///
  /// In ar, this message translates to:
  /// **'شغّل'**
  String get media_play;

  /// No description provided for @media_pause.
  ///
  /// In ar, this message translates to:
  /// **'وقّف'**
  String get media_pause;

  /// No description provided for @media_fullscreen.
  ///
  /// In ar, this message translates to:
  /// **'ملء الشاشة'**
  String get media_fullscreen;

  /// No description provided for @media_failed.
  ///
  /// In ar, this message translates to:
  /// **'الميديا مش راضية تشتغل'**
  String get media_failed;

  /// No description provided for @who_gets_points.
  ///
  /// In ar, this message translates to:
  /// **'مين ياخد النقط؟'**
  String get who_gets_points;

  /// No description provided for @nobody_answered.
  ///
  /// In ar, this message translates to:
  /// **'محدش جاوب صح'**
  String get nobody_answered;

  /// No description provided for @back_to_board.
  ///
  /// In ar, this message translates to:
  /// **'رجوع للوحة'**
  String get back_to_board;

  /// No description provided for @back_to_question.
  ///
  /// In ar, this message translates to:
  /// **'ارجع للسؤال'**
  String get back_to_question;

  /// No description provided for @bounce_question.
  ///
  /// In ar, this message translates to:
  /// **'{team} جاوب صح؟'**
  String bounce_question(String team);

  /// No description provided for @bounce_yes.
  ///
  /// In ar, this message translates to:
  /// **'أيوه، +{points} ل{team}'**
  String bounce_yes(int points, String team);

  /// No description provided for @bounce_no.
  ///
  /// In ar, this message translates to:
  /// **'لأ، −{points} من {team}'**
  String bounce_no(int points, String team);

  /// No description provided for @call_friend_ready.
  ///
  /// In ar, this message translates to:
  /// **'اتصلوا، ولما صاحبكم يرد دوسوا «ابدأ»'**
  String get call_friend_ready;

  /// No description provided for @call_friend_running.
  ///
  /// In ar, this message translates to:
  /// **'عداد السؤال واقف لحد ما المكالمة تخلص'**
  String get call_friend_running;

  /// No description provided for @helper_use.
  ///
  /// In ar, this message translates to:
  /// **'استخدمها'**
  String get helper_use;

  /// No description provided for @call_friend_start.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get call_friend_start;

  /// No description provided for @call_friend_end.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get call_friend_end;

  /// No description provided for @bench_pick_title.
  ///
  /// In ar, this message translates to:
  /// **'مين من {team} يقعد على جنب؟'**
  String bench_pick_title(String team);

  /// No description provided for @bench_pick_body.
  ///
  /// In ar, this message translates to:
  /// **'اللاعب ده مش هيشارك في السؤال ده بس'**
  String get bench_pick_body;

  /// No description provided for @result_winner.
  ///
  /// In ar, this message translates to:
  /// **'الفايز'**
  String get result_winner;

  /// No description provided for @result_draw_label.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get result_draw_label;

  /// No description provided for @result_draw_title.
  ///
  /// In ar, this message translates to:
  /// **'تعادل!'**
  String get result_draw_title;

  /// No description provided for @result_win_body.
  ///
  /// In ar, this message translates to:
  /// **'كسبوا بـ {score} نقطة، والفرق {diff} نقطة'**
  String result_win_body(int score, int diff);

  /// No description provided for @result_draw_body.
  ///
  /// In ar, this message translates to:
  /// **'الفريقين جابوا {score} نقطة'**
  String result_draw_body(int score);

  /// No description provided for @result_both.
  ///
  /// In ar, this message translates to:
  /// **'الفريقين'**
  String get result_both;

  /// No description provided for @points_unit.
  ///
  /// In ar, this message translates to:
  /// **'نقطة'**
  String get points_unit;

  /// No description provided for @play_again.
  ///
  /// In ar, this message translates to:
  /// **'العب تاني'**
  String get play_again;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @balance_title.
  ///
  /// In ar, this message translates to:
  /// **'رصيدي'**
  String get balance_title;

  /// No description provided for @balance_yours.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك'**
  String get balance_yours;

  /// No description provided for @balance_history.
  ///
  /// In ar, this message translates to:
  /// **'سجل المشتريات'**
  String get balance_history;

  /// No description provided for @balance_history_empty.
  ///
  /// In ar, this message translates to:
  /// **'لسه ماشتريتش جيمات'**
  String get balance_history_empty;

  /// No description provided for @purchase_done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get purchase_done;

  /// No description provided for @purchase_refunded.
  ///
  /// In ar, this message translates to:
  /// **'اترجع'**
  String get purchase_refunded;

  /// No description provided for @balance_free_available.
  ///
  /// In ar, this message translates to:
  /// **'الجيم المجاني: متاح'**
  String get balance_free_available;

  /// No description provided for @balance_free_used.
  ///
  /// In ar, this message translates to:
  /// **'الجيم المجاني: اتلعب'**
  String get balance_free_used;

  /// No description provided for @balance_owed.
  ///
  /// In ar, this message translates to:
  /// **'عليك {games}. هيتخصم من الشراء الجاي'**
  String balance_owed(String games);

  /// No description provided for @buy_games.
  ///
  /// In ar, this message translates to:
  /// **'اشتري جيمات'**
  String get buy_games;

  /// No description provided for @packages_subtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار الباقة اللي تناسبك'**
  String get packages_subtitle;

  /// No description provided for @packages_best.
  ///
  /// In ar, this message translates to:
  /// **'أوفر'**
  String get packages_best;

  /// No description provided for @packages_empty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش باقات دلوقتي'**
  String get packages_empty;

  /// No description provided for @packages_demo_note.
  ///
  /// In ar, this message translates to:
  /// **'وضع تجريبي: مفيش فلوس بتتدفع، والجيمات بتتضاف على رصيدك'**
  String get packages_demo_note;

  /// No description provided for @packages_note.
  ///
  /// In ar, this message translates to:
  /// **'الدفع عن طريق App Store أو Google Play، والجيمات بتتضاف لرصيدك على طول'**
  String get packages_note;

  /// No description provided for @price_egp.
  ///
  /// In ar, this message translates to:
  /// **'{amount} جنيه'**
  String price_egp(String amount);

  /// No description provided for @price_per_game.
  ///
  /// In ar, this message translates to:
  /// **'{price} للجيم'**
  String price_per_game(String price);

  /// No description provided for @out_of_games_title.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك خلص!'**
  String get out_of_games_title;

  /// No description provided for @out_of_games_subtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختار باقة وكمّل على الجيم ده'**
  String get out_of_games_subtitle;

  /// No description provided for @pay_success_title.
  ///
  /// In ar, this message translates to:
  /// **'الدفع تمّ بنجاح!'**
  String get pay_success_title;

  /// No description provided for @pay_success_body.
  ///
  /// In ar, this message translates to:
  /// **'{added} اتضافوا لرصيدك. رصيدك دلوقتي {total}.'**
  String pay_success_body(String added, String total);

  /// No description provided for @pay_success_in_game_body.
  ///
  /// In ar, this message translates to:
  /// **'{added} اتضافوا لرصيدك. والجيم ده هيتخصم منهم.'**
  String pay_success_in_game_body(String added);

  /// No description provided for @pay_failed_title.
  ///
  /// In ar, this message translates to:
  /// **'أوبس! الدفع ماتمّش'**
  String get pay_failed_title;

  /// No description provided for @pay_failed_body.
  ///
  /// In ar, this message translates to:
  /// **'مفيش جيمات اتضافت لرصيدك. جرّب تاني، أو راجع طريقة الدفع في المتجر.'**
  String get pay_failed_body;

  /// No description provided for @pay_try_again.
  ///
  /// In ar, this message translates to:
  /// **'حاول تاني'**
  String get pay_try_again;

  /// No description provided for @pay_pending_title.
  ///
  /// In ar, this message translates to:
  /// **'بنأكد الدفع مع المتجر'**
  String get pay_pending_title;

  /// No description provided for @pay_pending_body.
  ///
  /// In ar, this message translates to:
  /// **'الدفع وصل وبنتأكد منه. لو النت فصل، الجيمات هتتضاف لوحدها أول ما يرجع، وفلوسك مش هتضيع.'**
  String get pay_pending_body;

  /// No description provided for @game_status_active.
  ///
  /// In ar, this message translates to:
  /// **'شغالة'**
  String get game_status_active;

  /// No description provided for @game_status_finished.
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get game_status_finished;

  /// No description provided for @my_games_continue.
  ///
  /// In ar, this message translates to:
  /// **'كمّل'**
  String get my_games_continue;

  /// No description provided for @my_games_question.
  ///
  /// In ar, this message translates to:
  /// **'سؤال {number} من {total}'**
  String my_games_question(int number, int total);

  /// No description provided for @my_games_winner.
  ///
  /// In ar, this message translates to:
  /// **'الفايز: {name}'**
  String my_games_winner(String name);

  /// No description provided for @my_games_draw.
  ///
  /// In ar, this message translates to:
  /// **'تعادل'**
  String get my_games_draw;

  /// No description provided for @my_games_empty_title.
  ///
  /// In ar, this message translates to:
  /// **'لسه ملعبتش أي جيم'**
  String get my_games_empty_title;

  /// No description provided for @my_games_empty_body.
  ///
  /// In ar, this message translates to:
  /// **'أول جيم تلعبه هيتحفظ هنا، وتقدر تكمّله في أي وقت.'**
  String get my_games_empty_body;

  /// No description provided for @my_games_offline.
  ///
  /// In ar, this message translates to:
  /// **'مفيش نت: دي الجيمات اللي على الموبايل بس'**
  String get my_games_offline;

  /// No description provided for @full_name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالكامل'**
  String get full_name;

  /// No description provided for @full_name_hint.
  ///
  /// In ar, this message translates to:
  /// **'اسمك واسم العيلة'**
  String get full_name_hint;

  /// No description provided for @birthday_pick_hint.
  ///
  /// In ar, this message translates to:
  /// **'دوس واختار اليوم والشهر والسنة'**
  String get birthday_pick_hint;
}

class _LocDelegate extends LocalizationsDelegate<Loc> {
  const _LocDelegate();

  @override
  Future<Loc> load(Locale locale) {
    return SynchronousFuture<Loc>(lookupLoc(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_LocDelegate old) => false;
}

Loc lookupLoc(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'ar':
      {
        switch (locale.scriptCode) {
          case 'Latn':
            return LocArLatn();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return LocAr();
    case 'en':
      return LocEn();
  }

  throw FlutterError(
    'Loc.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
