import 'dart:typed_data';

import '../core/base_view_model.dart';
import '../data/models/case_paper.dart' show CasePaperSearchResult, Gender;
import '../data/models/generated_report.dart';
import '../data/models/main_report.dart';
import '../data/repositories/report_repository.dart';

/// ViewModel for the Main Report creation form (Generate Reports › Main Report)
/// — the platform's most detailed report.
class MainReportFormViewModel extends BaseViewModel {
  MainReportFormViewModel({required this.repository, this.editId});

  final ReportRepository repository;

  /// The existing report's id when editing, else `null` (creating new).
  final String? editId;
  bool get isEditing => editId != null;

  bool _loaded = false;
  /// `true` once an existing report's data has finished loading — or
  /// immediately when creating new (nothing to load).
  bool get isLoaded => !isEditing || _loaded;

  // --- Option lists -----------------------------------------------------
  /// Every number's (1-9) Physical remedies, flattened into one multiselect
  /// pool.
  static const physicalRemedies = [
    'गळ्यात किंवा बोटात माणिक रत्न (ruby) सोन्यामध्ये परिधान करावा',
    'तांबे धातूवर कोरलेले सूर्य यंत्र धारण करावे',
    'कपाळावर लाल गंधाचा टिळा नियमित लावावा',
    'गळ्यात किंवा बोटात मोती चांदीत परिधान करावा',
    'चांदीत कोरलेले चंद्र यंत्र धारण करावे',
    'स्फटीक माळ हातात किंवा गळ्यात परिधान करावी',
    'गळ्यात किंवा बोटामध्ये सोन्यामध्ये पिवळ्या रंगाचे पुष्कराज रत्न परिधान करावा',
    'सोन्यामध्ये कोरलेले गुरु यंत्र धारण करावा',
    'तुळशी किंवा रुद्राक्ष माळ परिधान करावी',
    'गळ्यात किंवा बोटामध्ये गोमेद रत्न सोन्यामध्ये परिधान करावा',
    'शीश्यावर कोरलेले शहू यंत्र धारण करावे',
    'पंचमुखी रुद्राक्ष धारण करावे',
    'गळ्यात किंवा बोटामध्ये हिरवा पाचू रत्न सोन्यामध्ये परीधान करावा',
    'सोन्यात कोरलेले बुध यंत्र धारण करावे',
    'स्फटीक माळ हातात किंवा गळ्यात परिधान करावे',
    'गळ्यात किंवा बोटामध्ये हिरा, झिरकॉन किंवा ओपल रत्न सोन्यामध्ये परीधाण करावे.',
    'सोन्या कोरलेले शुकयंत्र धारण करावा.',
    'सोन्याच्या रंगाचा पट्टा असलेले घड्याळ मनगटावरती धारण करावे.',
    'टायगर आय स्टोन किंवा कॅटस आय बोटामध्ये किंवा हातामध्ये चांदीत परिधान करावा.',
    'चांदीवर कोरलेले केतू यंत्र धारण करावे.',
    'सर्वसाधारणपणे  एकाच रंगाचे कपडे परिधान करावे.',
    'निळा नीलम रत्न किंवा ॲमेथिस्ट पेंडंट चांदीत परीधान करावे.',
    'चांदीवर कोरलेले शनी यंत्र धारण करावे.',
    'गळ्यात किंवा बोटात लाल पोवळा रत्न सोन्यामध्ये परिधान  करावे.',
    'तांब्याच्या धातूवर कोरलेले मंगल यंत्र  धारण करावे.',
    'स्वतःजवळ लॉपिस लाझुली, ॲमेथिस्ट खडा बाळगावा.',
  ];

  /// Every number's (1-9) Vastu remedies, flattened into one multiselect
  /// pool.
  static const vastuRemedies = [
    'दररोज घरात कापूर निलगिरी तेलाच्या दिव्यांनी जाळावा',
    'पूर्व दिशेला तांब्याच्या धातूचा सूर्य स्थापित करावा',
    'पूर्वच्या दिशेला लाल स्वस्तिक लावावा',
    'नैऋत्य दिशेला दोन पर्वताचा फोटो लावावे',
    'वायव्य दिशेला सफेद कॉटन कापड लावावे',
    'घरात ईशान्य दिशेला चांदीचा चंद्र ठेवावा',
    'ईशान्य दिशेला गौतम बुद्धांचा फोटो किंवा मूर्ती लावावी',
    'पश्चिम दिशेला ब्रह्मदेवाचा फोटो लावावी',
    'ईशान्य दिशेस सरस्वती देवीचा फोटो लावावा',
    'नैऋत्य दिशेस संतुलन करावे',
    'घरी चंदनाचे झाड लावावे किंवा घरी चंदन ठेवणे',
    'पश्चिम दिशेस भगवान विष्णूंचा फोटो / मूती ठेवावी',
    'नैऋत्य दिशेस उंच पर्वताचा फोटो लावण्यात यावा',
    'आग्नेय दिशेस देवी लक्ष्मीचा फोटो / मूर्ति/प्रतिमा  ठेवावी.',
    'घरामध्ये अगरबत्ती / सुगंधी वस्तूंचा वापर दररोज करावा.',
    'निळ्या रंगाच्या काचेच्या बाटलीमध्ये मनी प्लँट लावावा.',
    'ईशान्य दिशेस भगवान गौतम बुद्धांची मूर्ती ठेवावी.',
    'घराच्या प्रवेश द्वारावर दररोज स्वस्तिक काढावे.',
    'घराला नाव दयावे.',
    'घराच्या पश्चिमेस पवित्र जल ठेवण्यात हवावे.',
    'पश्चिमेला नाण्यांनी भरलेला पितळी डबा ठेवावा.',
    'तुमच्या घराचे नाव ५ अंकावरती आणावे.',
    'आग्नेय दिशेस लाल बल्ब लावावा.',
    'दक्षिणेकडे पंचमुखी हनुमानाचा फोटो स्थापित करावा.',
    'तुमच्या घराचे नाव ५ अंकावरती आणावे.',
  ];

  /// Every number's (1-9) Vedic remedies, flattened into one multiselect
  /// pool.
  static const vedicRemedies = [
    'नियमितपणे शंकराचे पूजन करावे',
    'सूर्य उगवल्यानंतर २ तासाच्या अगोदर सूर्याला अर्ग द्यावा',
    'रविवारचा उपवास धरावा',
    'शिवलिंगावर दूध मिश्रीत पाणी वापरून अभिषेक करावा',
    'रात्रीच्या वेळी चंद्रास दूध अर्पण करावे',
    'नियमित प्राणायाम करावे',
    'दररोज ब्रह्म गायत्री मंत्र पठण  करावे',
    'दररोज मंदिरात दर्शनास जावे',
    'दररोज भगवा गंध कपाळास लावावा',
    'दररोज गायत्री मंत्र पठन करावे',
    'दुधात बुडवून कुत्रा आणि कावळा यांना चपाती द्यावी',
    'मद्यपान आणि मांसाहार करू नये',
    'विष्णू सहस्रनामाचे पठण दररोज नियमितपणे करावे',
    'हिरवे मूग रात्रभर पाण्यात भिजवून पक्षांना खाण्यास द्यावे',
    'त्रिवेणी वृक्षाची लागवड परिसरात कारवी (वड, पिंपळ आणि कडू लिंब)',
    'दररोज लक्ष्मी श्रीसूक्त स्तोत्र पठण करावे.',
    'गाय - वासरांना चारा घालणे / स्रीयांचा सन्मान करावा',
    'शुक्रवारी उपवास धरावा.',
    'दररोज भगवान गणेशाची उपासना करावी.',
    'दररोज किमान ३ कुत्र्यांना अन्न दान करावे.',
    'गुरुवारी उपवास करावा तसेच प्राणायाम करावा.',
    'भगवान हनुमानाची आराधना करावी.',
    'गोमातांना दैनंदिन चार द्यावा.',
    'शनीवारी उपवास धरावा आणि दिवसाच्या सुरवातीला कोणत्याही गोष्टीस नाही म्हणू नये.',
    'भगवान शिवाची आराधना करावी.',
    'मंदिरामध्ये मंगळवारी लाल मसूर दान करावे.',
    'मंगळवारी उपवास धरावा.',
  ];
  static const colors = [
    'Red', 'Orange', 'Yellow', 'Green', 'Blue', 'Indigo', 'Violet',
    'White', 'Gold', 'Silver', 'Maroon', 'Pink', 'Brown', 'Grey',
  ];
  static final dates =
      List<String>.generate(31, (i) => '${i + 1}');
  static final alphabets = List<String>.generate(
      26, (i) => String.fromCharCode(65 + i));

  // --- Case Paper ------------------------------------------------------
  DateTime caseDate = DateTime.now();
  String? linkedCasePaper;
  String? linkedCasePaperLabel;
  Language? languageType;

  // --- Linked Case Paper passthrough ------------------------------------
  // No dedicated UI for these — they're carried straight from whichever
  // Case Paper is linked via "Search Casepaper", and sent to the API as-is.
  // Name and Business Names are the exception: those are displayed in (and
  // sourced from) the existing Name Syn Option 1 / Business Name
  // Synchronization fields instead of a separate, duplicate field.
  Gender? linkedGender;
  DateTime? linkedDateOfBirth;
  String? linkedNickname1;
  String? linkedNickname2;
  List<String> linkedChallenges = [];
  List<String> linkedMobileNumbers = [];

  // --- Name Syn Options ----------------------------------------------
  final List<NameSynOption> nameSynOptions = [const NameSynOption()];

  // --- Business ------------------------------------------------------
  final List<String> businessNameSyncs = [''];

  // --- Remedies ------------------------------------------------------
  List<String> physicalRemedy = [];
  List<String> vastuRemedy = [];
  List<String> vedicRemedy = [];

  // --- Numbers ------------------------------------------------------
  List<int> favourableNumbers = [];
  List<int> nonFavourableNumbers = [];

  // --- Dates ------------------------------------------------------
  List<String> favourableDates = [];
  List<String> nonFavourableDates = [];

  // --- Colors ------------------------------------------------------
  List<String> favourableColors = [];
  List<String> nonFavourableColors = [];

  // --- Alphabets --------------------------------------------------
  List<String> favourableAlphabets = [];
  List<String> nonFavourableAlphabets = [];

  // --- Suggestions ----------------------------------------------
  String emailSuggestions = '';
  String mobileNumberSuggestions = '';
  String suggestedTotalForMobile = '';
  String suggestedHouseNumbers = '';
  String suggestedAccountNumber = '';
  String otherRemedies = '';

  // --- Templates ------------------------------------------------
  int frontCoverLayout = 0;
  int borderLayout = 0;

  GeneratedReport? _created;
  GeneratedReport? get created => _created;

  bool _loadingLinkedCasePaper = false;
  /// `true` while the selected search result's full Case Paper is being
  /// fetched to prefill this form.
  bool get isLoadingLinkedCasePaper => _loadingLinkedCasePaper;

  // --- Mutations -----------------------------------------------------
  void setCaseDate(DateTime v) => _set(() => caseDate = v);
  void setLanguageType(Language? v) => _set(() => languageType = v);

  /// Looks up existing Case Papers by name for the "Search Casepaper" field.
  Future<List<CasePaperSearchResult>> searchCasePapers(String text) =>
      repository.searchCasePapers(text);

  /// Streams the linked Case Paper's generated PDF, for the inline preview
  /// shown once one is selected.
  Future<Uint8List> fetchLinkedCasePaperPdf() {
    final id = linkedCasePaper;
    if (id == null) {
      throw Exception('No case paper linked yet.');
    }
    return repository.fetchReportPdf(
      GeneratedReport(
        id: id,
        kind: ReportKind.casePaper,
        clientName: linkedCasePaperLabel ?? '',
        createdOn: DateTime.now(),
        status: ReportStatus.ready,
        pages: 0,
      ),
    );
  }

  /// Called when the user taps a "Search Casepaper" result. Links it, then
  /// fetches its full `GET /reports/case-paper/{id}/summary` data — this
  /// becomes the Main Report's actual client identity (first/middle/last
  /// name, gender, DOB, nicknames, challenges, business names, mobile
  /// numbers), carried through to the create/update payload as-is — except
  /// name and business names, which are displayed in (and read back from)
  /// the existing Name Syn Option 1 / Business Name Synchronization fields
  /// instead of a separate, duplicate field.
  Future<void> setLinkedCasePaper(CasePaperSearchResult result) async {
    linkedCasePaper = result.caseId;
    linkedCasePaperLabel = result.displayName;
    _loadingLinkedCasePaper = true;
    notifyListeners();
    try {
      final paper = await repository.fetchCasePaperSummary(result.caseId);
      nameSynOptions[0] = NameSynOption(
        firstName: paper.name,
        middleName: paper.middleName ?? '',
        surname: paper.surname,
      );
      businessNameSyncs
        ..clear()
        ..addAll(paper.businessNames.isEmpty ? [''] : paper.businessNames);
      linkedGender = paper.gender;
      linkedDateOfBirth = paper.dateOfBirth;
      linkedNickname1 = paper.nickname1;
      linkedNickname2 = paper.nickname2;
      linkedChallenges = paper.challenges;
      linkedMobileNumbers = paper.mobileNumbers;
      languageType = paper.languageType;
      favourableNumbers = paper.favourableNumbers;
      nonFavourableNumbers = paper.nonFavourableNumbers;
      _loadingLinkedCasePaper = false;
      notifyListeners();
    } catch (e) {
      _loadingLinkedCasePaper = false;
      setError(e);
    }
  }

  void setNameSyn(int i,
          {String? firstName, String? middleName, String? surname}) =>
      _touch(() => nameSynOptions[i] = nameSynOptions[i].copyWith(
            firstName: firstName,
            middleName: middleName,
            surname: surname,
          ));
  void addNameSyn() => _set(() => nameSynOptions.add(const NameSynOption()));
  void removeNameSyn(int i) => _set(() {
        nameSynOptions.removeAt(i);
        if (nameSynOptions.isEmpty) {
          nameSynOptions.add(const NameSynOption());
        }
      });

  void setBusinessNameSync(int i, String v) =>
      _touch(() => businessNameSyncs[i] = v);
  void addBusinessNameSync() => _set(
      () => businessNameSyncs.length < 5 ? businessNameSyncs.add('') : null);
  void removeBusinessNameSync(int i) => _set(() {
        businessNameSyncs.removeAt(i);
        if (businessNameSyncs.isEmpty) businessNameSyncs.add('');
      });

  void setPhysicalRemedy(List<String> v) => _set(() => physicalRemedy = v);
  void setVastuRemedy(List<String> v) => _set(() => vastuRemedy = v);
  void setVedicRemedy(List<String> v) => _set(() => vedicRemedy = v);

  void setFavourableNumbers(List<int> v) => _set(() => favourableNumbers = v);
  void setNonFavourableNumbers(List<int> v) =>
      _set(() => nonFavourableNumbers = v);

  void setFavourableDates(List<String> v) => _set(() => favourableDates = v);
  void setNonFavourableDates(List<String> v) =>
      _set(() => nonFavourableDates = v);
  void setFavourableColors(List<String> v) => _set(() => favourableColors = v);
  void setNonFavourableColors(List<String> v) =>
      _set(() => nonFavourableColors = v);
  void setFavourableAlphabets(List<String> v) =>
      _set(() => favourableAlphabets = v);
  void setNonFavourableAlphabets(List<String> v) =>
      _set(() => nonFavourableAlphabets = v);

  void setEmailSuggestions(String v) => _touch(() => emailSuggestions = v);
  void setMobileNumberSuggestions(String v) =>
      _touch(() => mobileNumberSuggestions = v);
  void setSuggestedTotalForMobile(String v) =>
      _touch(() => suggestedTotalForMobile = v);
  void setSuggestedHouseNumbers(String v) =>
      _touch(() => suggestedHouseNumbers = v);
  void setSuggestedAccountNumber(String v) =>
      _touch(() => suggestedAccountNumber = v);
  void setOtherRemedies(String v) => _touch(() => otherRemedies = v);

  void setFrontCoverLayout(int i) => _set(() => frontCoverLayout = i);
  void setBorderLayout(int i) => _set(() => borderLayout = i);

  /// Live-updates derived display (e.g. the Chaldean name-number badge) on
  /// every keystroke, same as [_set] — text fields don't get a cheaper path
  /// because their badges must react without delay.
  void _touch(void Function() mutate) => _set(mutate);

  void _set(void Function() mutate) {
    mutate();
    if (hasError) {
      setIdle();
    } else {
      notifyListeners();
    }
  }

  String? get validationError {
    // A freshly linked Case Paper sets `linkedCasePaper`; editing an
    // existing report sets it straight to `editId` (loadForEdit) since
    // every report type is a flag on the same underlying record — either
    // counts as "linked".
    final hasLinkedIdentity = linkedCasePaper != null ||
        nameSynOptions.any((o) => !o.isBlank);
    if (!hasLinkedIdentity) {
      return 'Search and link a Case Paper first.';
    }
    if (!isEditing && languageType == null) return 'Language is required.';
    return null;
  }

  /// Which field [validationError] is currently about — mirrors its checks
  /// in the same order, so the screen can show the message under that field
  /// and scroll to it, instead of in a banner above the Save button.
  String? get erroredField {
    final hasLinkedIdentity = linkedCasePaper != null ||
        nameSynOptions.any((o) => !o.isBlank);
    if (!hasLinkedIdentity) return 'linkedCasePaper';
    if (!isEditing && languageType == null) return 'language';
    return null;
  }

  MainReport _compose() {
    String? clean(String v) => v.trim().isEmpty ? null : v.trim();
    List<String> cleanList(List<String> src) =>
        src.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    // Name Syn Option 1 is the Main Report's actual client identity — there
    // is no separate field for it, matching how Business Name
    // Synchronization doubles as the business-name identity below.
    final primaryName = nameSynOptions.isNotEmpty
        ? nameSynOptions.first
        : const NameSynOption();
    return MainReport(
      caseDate: caseDate,
      linkedCasePaper: linkedCasePaper,
      languageType: languageType,
      clientFirstName: clean(primaryName.firstName),
      clientMiddleName: clean(primaryName.middleName),
      clientSurname: clean(primaryName.surname),
      gender: linkedGender,
      dateOfBirth: linkedDateOfBirth,
      nickname1: linkedNickname1,
      nickname2: linkedNickname2,
      challenges: cleanList(linkedChallenges),
      businessNames: cleanList(businessNameSyncs),
      mobileNumbers: cleanList(linkedMobileNumbers),
      nameSynOptions: nameSynOptions.where((o) => !o.isBlank).toList(),
      businessNameSyncs: cleanList(businessNameSyncs),
      physicalRemedy: physicalRemedy,
      vastuRemedy: vastuRemedy,
      vedicRemedy: vedicRemedy,
      favourableNumbers: favourableNumbers,
      nonFavourableNumbers: nonFavourableNumbers,
      favourableDates: favourableDates,
      nonFavourableDates: nonFavourableDates,
      favourableColors: favourableColors,
      nonFavourableColors: nonFavourableColors,
      favourableAlphabets: favourableAlphabets,
      nonFavourableAlphabets: nonFavourableAlphabets,
      emailSuggestions: clean(emailSuggestions),
      mobileNumberSuggestions: clean(mobileNumberSuggestions),
      suggestedTotalForMobile: clean(suggestedTotalForMobile),
      suggestedHouseNumbers: clean(suggestedHouseNumbers),
      suggestedAccountNumber: clean(suggestedAccountNumber),
      otherRemedies: clean(otherRemedies),
      frontCoverLayout: frontCoverLayout,
      borderLayout: borderLayout,
    );
  }

  /// Loads an existing report's data to prefill the form. No-op when
  /// creating new ([editId] is `null`).
  ///
  /// `name_syn_opt`/`b_name_syn_opt`/`remedies` aren't stored in a fully
  /// structured way server-side (see [MainReport.fromApiJson]), so only the
  /// primary Name Syn Option and the simple fields are guaranteed to come
  /// back intact.
  Future<void> loadForEdit() async {
    if (editId == null) return;
    setBusy();
    try {
      final paper = await repository.fetchMainReportForEdit(editId!);
      caseDate = paper.caseDate;
      linkedCasePaperLabel = paper.clientName == 'Main Report'
          ? null
          : paper.clientName;
      languageType = paper.languageType;
      linkedGender = paper.gender;
      linkedDateOfBirth = paper.dateOfBirth;
      linkedNickname1 = paper.nickname1;
      linkedNickname2 = paper.nickname2;
      linkedChallenges = paper.challenges;
      linkedMobileNumbers = paper.mobileNumbers;
      // Name Syn Option 1 doubles as the client identity — if the saved
      // report has no Name Syn Options of its own, fall back to its
      // top-level identity fields so a report saved before this changed
      // still shows a name here.
      nameSynOptions
        ..clear()
        ..addAll(paper.nameSynOptions.isNotEmpty
            ? paper.nameSynOptions
            : [
                NameSynOption(
                  firstName: paper.clientFirstName ?? '',
                  middleName: paper.clientMiddleName ?? '',
                  surname: paper.clientSurname ?? '',
                ),
              ]);
      // Business Name Synchronization doubles as the business-name identity
      // the same way — fall back to the top-level business names.
      businessNameSyncs
        ..clear()
        ..addAll(paper.businessNameSyncs.isNotEmpty
            ? paper.businessNameSyncs
            : (paper.businessNames.isEmpty ? [''] : paper.businessNames));
      physicalRemedy = paper.physicalRemedy;
      vastuRemedy = paper.vastuRemedy;
      vedicRemedy = paper.vedicRemedy;
      favourableNumbers = paper.favourableNumbers;
      nonFavourableNumbers = paper.nonFavourableNumbers;
      favourableDates = paper.favourableDates;
      nonFavourableDates = paper.nonFavourableDates;
      favourableColors = paper.favourableColors;
      nonFavourableColors = paper.nonFavourableColors;
      favourableAlphabets = paper.favourableAlphabets;
      nonFavourableAlphabets = paper.nonFavourableAlphabets;
      emailSuggestions = paper.emailSuggestions ?? '';
      mobileNumberSuggestions = paper.mobileNumberSuggestions ?? '';
      suggestedTotalForMobile = paper.suggestedTotalForMobile ?? '';
      suggestedHouseNumbers = paper.suggestedHouseNumbers ?? '';
      suggestedAccountNumber = paper.suggestedAccountNumber ?? '';
      otherRemedies = paper.otherRemedies ?? '';
      frontCoverLayout = paper.frontCoverLayout;
      borderLayout = paper.borderLayout;
      // Every report type (Case Paper, Mini/Mobile/Main Report) is a flag
      // (`generate_casepaper`/`generate_main_report`/…) on the *same*
      // underlying record, not a separate one with its own id — so the Main
      // Report's own `editId` already *is* its linked Case Paper's id. No
      // search needed to re-link it on edit.
      linkedCasePaper = editId;
      _loaded = true;
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<bool> save() async {
    final error = validationError;
    if (error != null) {
      setError(error);
      return false;
    }
    setBusy();
    try {
      _created = isEditing
          ? await repository.updateMainReport(editId!, _compose())
          : await repository.createMainReport(_compose());
      setSuccess();
      return true;
    } catch (e) {
      setError(e);
      return false;
    }
  }
}
