
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'services/auth_service.dart';
import 'screens/farmer_dashboard_screen.dart';

void main() {
  runApp(const FarmSetuApp());
}

// --------------------------------------------------
// TRANSLATIONS
// --------------------------------------------------

class AppText {
  static const Map<String, Map<String, String>> translations = {
    'English': {
      'welcome': 'Welcome, Farmer!',
      'tagline': 'Bridging Farmers with Smarter Decisions',
      'description': 'Your smart farming companion. Get crop information, plant care guidance and agricultural services in one place.',
      'chooseLanguage': 'Choose your language',
      'getStarted': 'Get Started',
      'footer': 'Growing Together, Farming Smarter.',
      'login': 'Farmer Login',
      'welcomeBack': 'Welcome Back!',
      'selectedLanguage': 'Selected language',
      'mobile': 'Mobile Number',
      'enterMobile': 'Enter your mobile number',
      'password': 'Password',
      'enterPassword': 'Enter your password',
      'loginButton': 'Login',
      'createAccountLink': 'New to FarmSetu? Create Account',
      'registration': 'Farmer Registration',
      'createAccount': 'Create Your Account',
      'fullName': 'Full Name',
      'enterName': 'Enter your full name',
      'email': 'Email Address (Optional)',
      'enterEmail': 'Enter your email address',
      'village': 'Village',
      'enterVillage': 'Enter your village',
      'district': 'District',
      'enterDistrict': 'Enter your district',
      'confirmPassword': 'Confirm Password',
      'confirmPasswordHint': 'Re-enter your password',
      'createButton': 'Create Account',
      'alreadyAccount': 'Already have an account? Login',
      'enterNameError': 'Please enter your name',
      'nameLengthError': 'Name must contain at least 3 characters',
      'mobileError': 'Enter a valid 10-digit mobile number',
      'emailError': 'Enter a valid email address',
      'villageError': 'Please enter your village',
      'districtError': 'Please enter your district',
      'passwordError': 'Please create a password',
      'passwordLengthError': 'Use at least 8 characters',
      'confirmError': 'Please confirm your password',
      'passwordMatchError': 'Passwords do not match',
      'loginSuccess': 'Input validation successful! Backend login will be connected later.',
      'registerSuccess': 'Registration form validated! Database connection will be added later.',
    },

    'मराठी': {
      'welcome': 'शेतकरी मित्रांनो, स्वागत आहे!',
      'tagline': 'शेतकऱ्यांना स्मार्ट निर्णयांशी जोडणे',
      'description': 'तुमचा स्मार्ट शेती सहाय्यक. पीक माहिती, वनस्पतींची काळजी आणि कृषी सेवा एकाच ठिकाणी मिळवा.',
      'chooseLanguage': 'तुमची भाषा निवडा',
      'getStarted': 'सुरू करा',
      'footer': 'एकत्र प्रगती करूया, स्मार्ट शेती करूया.',
      'login': 'शेतकरी लॉगिन',
      'welcomeBack': 'पुन्हा स्वागत आहे!',
      'selectedLanguage': 'निवडलेली भाषा',
      'mobile': 'मोबाईल क्रमांक',
      'enterMobile': 'तुमचा मोबाईल क्रमांक टाका',
      'password': 'पासवर्ड',
      'enterPassword': 'तुमचा पासवर्ड टाका',
      'loginButton': 'लॉगिन करा',
      'createAccountLink': 'FarmSetu वर नवीन आहात? खाते तयार करा',
      'registration': 'शेतकरी नोंदणी',
      'createAccount': 'तुमचे खाते तयार करा',
      'fullName': 'पूर्ण नाव',
      'enterName': 'तुमचे पूर्ण नाव टाका',
      'email': 'ईमेल पत्ता (पर्यायी)',
      'enterEmail': 'तुमचा ईमेल पत्ता टाका',
      'village': 'गाव',
      'enterVillage': 'तुमच्या गावाचे नाव टाका',
      'district': 'जिल्हा',
      'enterDistrict': 'तुमच्या जिल्ह्याचे नाव टाका',
      'confirmPassword': 'पासवर्डची पुष्टी करा',
      'confirmPasswordHint': 'पासवर्ड पुन्हा टाका',
      'createButton': 'खाते तयार करा',
      'alreadyAccount': 'आधीच खाते आहे? लॉगिन करा',
      'enterNameError': 'कृपया तुमचे नाव टाका',
      'nameLengthError': 'नावात किमान ३ अक्षरे असावीत',
      'mobileError': 'योग्य १० अंकी मोबाईल क्रमांक टाका',
      'emailError': 'योग्य ईमेल पत्ता टाका',
      'villageError': 'कृपया गावाचे नाव टाका',
      'districtError': 'कृपया जिल्ह्याचे नाव टाका',
      'passwordError': 'कृपया पासवर्ड तयार करा',
      'passwordLengthError': 'किमान ८ अक्षरे वापरा',
      'confirmError': 'कृपया पासवर्डची पुष्टी करा',
      'passwordMatchError': 'दोन्ही पासवर्ड जुळत नाहीत',
      'loginSuccess': 'माहिती योग्य आहे! लॉगिन सेवा नंतर जोडली जाईल.',
      'registerSuccess': 'नोंदणी फॉर्म योग्य आहे! डेटाबेस नंतर जोडला जाईल.',
    },

    'हिन्दी': {
      'welcome': 'किसान भाइयों, आपका स्वागत है!',
      'tagline': 'किसानों को बेहतर निर्णयों से जोड़ना',
      'description': 'आपका स्मार्ट खेती सहायक। फसल की जानकारी, पौधों की देखभाल और कृषि सेवाएँ एक ही जगह पाएँ।',
      'chooseLanguage': 'अपनी भाषा चुनें',
      'getStarted': 'शुरू करें',
      'footer': 'साथ मिलकर आगे बढ़ें, स्मार्ट खेती करें।',
      'login': 'किसान लॉगिन',
      'welcomeBack': 'आपका फिर से स्वागत है!',
      'selectedLanguage': 'चुनी गई भाषा',
      'mobile': 'मोबाइल नंबर',
      'enterMobile': 'अपना मोबाइल नंबर दर्ज करें',
      'password': 'पासवर्ड',
      'enterPassword': 'अपना पासवर्ड दर्ज करें',
      'loginButton': 'लॉगिन करें',
      'createAccountLink': 'FarmSetu पर नए हैं? खाता बनाएँ',
      'registration': 'किसान पंजीकरण',
      'createAccount': 'अपना खाता बनाएँ',
      'fullName': 'पूरा नाम',
      'enterName': 'अपना पूरा नाम दर्ज करें',
      'email': 'ईमेल पता (वैकल्पिक)',
      'enterEmail': 'अपना ईमेल पता दर्ज करें',
      'village': 'गाँव',
      'enterVillage': 'अपने गाँव का नाम दर्ज करें',
      'district': 'जिला',
      'enterDistrict': 'अपने जिले का नाम दर्ज करें',
      'confirmPassword': 'पासवर्ड की पुष्टि करें',
      'confirmPasswordHint': 'पासवर्ड दोबारा दर्ज करें',
      'createButton': 'खाता बनाएँ',
      'alreadyAccount': 'पहले से खाता है? लॉगिन करें',
      'enterNameError': 'कृपया अपना नाम दर्ज करें',
      'nameLengthError': 'नाम में कम से कम 3 अक्षर होने चाहिए',
      'mobileError': 'सही 10 अंकों का मोबाइल नंबर दर्ज करें',
      'emailError': 'सही ईमेल पता दर्ज करें',
      'villageError': 'कृपया गाँव का नाम दर्ज करें',
      'districtError': 'कृपया जिले का नाम दर्ज करें',
      'passwordError': 'कृपया पासवर्ड बनाएँ',
      'passwordLengthError': 'कम से कम 8 अक्षर इस्तेमाल करें',
      'confirmError': 'कृपया पासवर्ड की पुष्टि करें',
      'passwordMatchError': 'दोनों पासवर्ड मेल नहीं खाते',
      'loginSuccess': 'जानकारी सही है! लॉगिन सेवा बाद में जोड़ी जाएगी।',
      'registerSuccess': 'पंजीकरण फॉर्म सही है! डेटाबेस बाद में जोड़ा जाएगा।',
    },

    'தமிழ்': {
      'welcome': 'விவசாயிகளே, வரவேற்கிறோம்!',
      'tagline': 'விவசாயிகளை சிறந்த முடிவுகளுடன் இணைத்தல்',
      'description': 'உங்கள் ஸ்மார்ட் விவசாய உதவியாளர். பயிர் தகவல், தாவர பராமரிப்பு மற்றும் விவசாய சேவைகளை ஒரே இடத்தில் பெறுங்கள்.',
      'chooseLanguage': 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்',
      'getStarted': 'தொடங்குங்கள்',
      'footer': 'ஒன்றாக வளர்வோம், சிறந்த விவசாயம் செய்வோம்.',
      'login': 'விவசாயி உள்நுழைவு',
      'welcomeBack': 'மீண்டும் வரவேற்கிறோம்!',
      'selectedLanguage': 'தேர்ந்தெடுக்கப்பட்ட மொழி',
      'mobile': 'கைபேசி எண்',
      'enterMobile': 'உங்கள் கைபேசி எண்ணை உள்ளிடவும்',
      'password': 'கடவுச்சொல்',
      'enterPassword': 'உங்கள் கடவுச்சொல்லை உள்ளிடவும்',
      'loginButton': 'உள்நுழைய',
      'createAccountLink': 'FarmSetu-வில் புதியவரா? கணக்கை உருவாக்கவும்',
      'registration': 'விவசாயி பதிவு',
      'createAccount': 'உங்கள் கணக்கை உருவாக்கவும்',
      'fullName': 'முழு பெயர்',
      'enterName': 'உங்கள் முழு பெயரை உள்ளிடவும்',
      'email': 'மின்னஞ்சல் முகவரி (விருப்பம்)',
      'enterEmail': 'உங்கள் மின்னஞ்சலை உள்ளிடவும்',
      'village': 'கிராமம்',
      'enterVillage': 'உங்கள் கிராமத்தின் பெயரை உள்ளிடவும்',
      'district': 'மாவட்டம்',
      'enterDistrict': 'உங்கள் மாவட்டத்தின் பெயரை உள்ளிடவும்',
      'confirmPassword': 'கடவுச்சொல்லை உறுதிப்படுத்தவும்',
      'confirmPasswordHint': 'கடவுச்சொல்லை மீண்டும் உள்ளிடவும்',
      'createButton': 'கணக்கை உருவாக்கவும்',
      'alreadyAccount': 'ஏற்கனவே கணக்கு உள்ளதா? உள்நுழையவும்',
      'enterNameError': 'உங்கள் பெயரை உள்ளிடவும்',
      'nameLengthError': 'குறைந்தது 3 எழுத்துகள் இருக்க வேண்டும்',
      'mobileError': 'சரியான 10 இலக்க கைபேசி எண்ணை உள்ளிடவும்',
      'emailError': 'சரியான மின்னஞ்சலை உள்ளிடவும்',
      'villageError': 'கிராமத்தின் பெயரை உள்ளிடவும்',
      'districtError': 'மாவட்டத்தின் பெயரை உள்ளிடவும்',
      'passwordError': 'கடவுச்சொல்லை உருவாக்கவும்',
      'passwordLengthError': 'குறைந்தது 8 எழுத்துகள் பயன்படுத்தவும்',
      'confirmError': 'கடவுச்சொல்லை உறுதிப்படுத்தவும்',
      'passwordMatchError': 'கடவுச்சொற்கள் பொருந்தவில்லை',
      'loginSuccess': 'சரிபார்ப்பு வெற்றிகரமாக முடிந்தது! உள்நுழைவு பின்னர் இணைக்கப்படும்.',
      'registerSuccess': 'பதிவு படிவம் சரிபார்க்கப்பட்டது! தரவுத்தளம் பின்னர் இணைக்கப்படும்.',
    },

    'తెలుగు': {
      'welcome': 'రైతులకు స్వాగతం!',
      'tagline': 'రైతులను మెరుగైన నిర్ణయాలతో అనుసంధానించడం',
      'description': 'మీ స్మార్ట్ వ్యవసాయ సహాయకుడు. పంట సమాచారం, మొక్కల సంరక్షణ మరియు వ్యవసాయ సేవలను ఒకే చోట పొందండి.',
      'chooseLanguage': 'మీ భాషను ఎంచుకోండి',
      'getStarted': 'ప్రారంభించండి',
      'footer': 'కలిసి ఎదుగుదాం, స్మార్ట్ వ్యవసాయం చేద్దాం.',
      'login': 'రైతు లాగిన్',
      'welcomeBack': 'మళ్లీ స్వాగతం!',
      'selectedLanguage': 'ఎంచుకున్న భాష',
      'mobile': 'మొబైల్ నంబర్',
      'enterMobile': 'మీ మొబైల్ నంబర్ నమోదు చేయండి',
      'password': 'పాస్‌వర్డ్',
      'enterPassword': 'మీ పాస్‌వర్డ్ నమోదు చేయండి',
      'loginButton': 'లాగిన్',
      'createAccountLink': 'FarmSetu లో కొత్తవారా? ఖాతా సృష్టించండి',
      'registration': 'రైతు నమోదు',
      'createAccount': 'మీ ఖాతాను సృష్టించండి',
      'fullName': 'పూర్తి పేరు',
      'enterName': 'మీ పూర్తి పేరు నమోదు చేయండి',
      'email': 'ఈమెయిల్ చిరునామా (ఐచ్ఛికం)',
      'enterEmail': 'మీ ఈమెయిల్ నమోదు చేయండి',
      'village': 'గ్రామం',
      'enterVillage': 'మీ గ్రామం పేరు నమోదు చేయండి',
      'district': 'జిల్లా',
      'enterDistrict': 'మీ జిల్లా పేరు నమోదు చేయండి',
      'confirmPassword': 'పాస్‌వర్డ్ నిర్ధారించండి',
      'confirmPasswordHint': 'పాస్‌వర్డ్ మళ్లీ నమోదు చేయండి',
      'createButton': 'ఖాతా సృష్టించండి',
      'alreadyAccount': 'ఇప్పటికే ఖాతా ఉందా? లాగిన్ చేయండి',
      'enterNameError': 'దయచేసి మీ పేరు నమోదు చేయండి',
      'nameLengthError': 'కనీసం 3 అక్షరాలు ఉండాలి',
      'mobileError': 'సరైన 10 అంకెల మొబైల్ నంబర్ నమోదు చేయండి',
      'emailError': 'సరైన ఈమెయిల్ నమోదు చేయండి',
      'villageError': 'దయచేసి గ్రామం పేరు నమోదు చేయండి',
      'districtError': 'దయచేసి జిల్లా పేరు నమోదు చేయండి',
      'passwordError': 'దయచేసి పాస్‌వర్డ్ సృష్టించండి',
      'passwordLengthError': 'కనీసం 8 అక్షరాలు ఉపయోగించండి',
      'confirmError': 'దయచేసి పాస్‌వర్డ్ నిర్ధారించండి',
      'passwordMatchError': 'పాస్‌వర్డ్‌లు సరిపోలడం లేదు',
      'loginSuccess': 'వివరాలు సరిగా ఉన్నాయి! లాగిన్ సేవ తర్వాత అనుసంధానించబడుతుంది.',
      'registerSuccess': 'నమోదు ఫారం సరిగా ఉంది! డేటాబేస్ తర్వాత అనుసంధానించబడుతుంది.',
    },

    'ગુજરાતી': {
      'welcome': 'ખેડૂત મિત્રો, આપનું સ્વાગત છે!',
      'tagline': 'ખેડૂતોને વધુ સારા નિર્ણયો સાથે જોડવું',
      'description': 'તમારો સ્માર્ટ ખેતી સહાયક. પાકની માહિતી, છોડની સંભાળ અને કૃષિ સેવાઓ એક જ જગ્યાએ મેળવો.',
      'chooseLanguage': 'તમારી ભાષા પસંદ કરો',
      'getStarted': 'શરૂ કરો',
      'footer': 'સાથે મળીને આગળ વધીએ, સ્માર્ટ ખેતી કરીએ.',
      'login': 'ખેડૂત લૉગિન',
      'welcomeBack': 'ફરીથી સ્વાગત છે!',
      'selectedLanguage': 'પસંદ કરેલી ભાષા',
      'mobile': 'મોબાઇલ નંબર',
      'enterMobile': 'તમારો મોબાઇલ નંબર દાખલ કરો',
      'password': 'પાસવર્ડ',
      'enterPassword': 'તમારો પાસવર્ડ દાખલ કરો',
      'loginButton': 'લૉગિન કરો',
      'createAccountLink': 'FarmSetu પર નવા છો? ખાતું બનાવો',
      'registration': 'ખેડૂત નોંધણી',
      'createAccount': 'તમારું ખાતું બનાવો',
      'fullName': 'પૂરું નામ',
      'enterName': 'તમારું પૂરું નામ દાખલ કરો',
      'email': 'ઈમેલ સરનામું (વૈકલ્પિક)',
      'enterEmail': 'તમારું ઈમેલ દાખલ કરો',
      'village': 'ગામ',
      'enterVillage': 'તમારા ગામનું નામ દાખલ કરો',
      'district': 'જિલ્લા',
      'enterDistrict': 'તમારા જિલ્લાનું નામ દાખલ કરો',
      'confirmPassword': 'પાસવર્ડની પુષ્ટિ કરો',
      'confirmPasswordHint': 'પાસવર્ડ ફરીથી દાખલ કરો',
      'createButton': 'ખાતું બનાવો',
      'alreadyAccount': 'પહેલેથી ખાતું છે? લૉગિન કરો',
      'enterNameError': 'કૃપા કરીને તમારું નામ દાખલ કરો',
      'nameLengthError': 'નામમાં ઓછામાં ઓછા 3 અક્ષરો હોવા જોઈએ',
      'mobileError': 'યોગ્ય 10 અંકનો મોબાઇલ નંબર દાખલ કરો',
      'emailError': 'યોગ્ય ઈમેલ સરનામું દાખલ કરો',
      'villageError': 'કૃપા કરીને ગામનું નામ દાખલ કરો',
      'districtError': 'કૃપા કરીને જિલ્લાનું નામ દાખલ કરો',
      'passwordError': 'કૃપા કરીને પાસવર્ડ બનાવો',
      'passwordLengthError': 'ઓછામાં ઓછા 8 અક્ષરો વાપરો',
      'confirmError': 'કૃપા કરીને પાસવર્ડની પુષ્ટિ કરો',
      'passwordMatchError': 'બંને પાસવર્ડ મેળ ખાતા નથી',
      'loginSuccess': 'માહિતી સાચી છે! લૉગિન સેવા પછી જોડવામાં આવશે.',
      'registerSuccess': 'નોંધણી ફોર્મ સાચું છે! ડેટાબેઝ પછી જોડવામાં આવશે.',
    },
  };

  static String get(String language, String key) {
    return translations[language]?[key] ??
        translations['English']![key] ??
        key;
  }
}

// --------------------------------------------------
// MAIN APPLICATION
// --------------------------------------------------

class FarmSetuApp extends StatelessWidget {
  const FarmSetuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FarmSetu',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF267A3E),
        ),
        useMaterial3: true,
      ),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
      home: const WelcomeScreen(),
    );
  }
}

// --------------------------------------------------
// WELCOME SCREEN
// --------------------------------------------------

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String selectedLanguage = 'English';

  final List<String> languages = [
    'English',
    'मराठी',
    'हिन्दी',
    'தமிழ்',
    'తెలుగు',
    'ગુજરાતી',
  ];

  String t(String key) => AppText.get(selectedLanguage, key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              primary: true,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          height: 105,
                          width: 105,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2F1E3),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Icon(
                            Icons.agriculture,
                            size: 65,
                            color: Color(0xFF267A3E),
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'FarmSetu',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF267A3E),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t('tagline'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 35),
                        Text(
                          t('welcome'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF244D2B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t('description'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.7,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 35),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            t('chooseLanguage'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: selectedLanguage,
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            prefixIcon: const Icon(Icons.language),
                          ),
                          items: languages.map((language) {
                            return DropdownMenuItem(
                              value: language,
                              child: Text(language),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                selectedLanguage = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF267A3E),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginScreen(
                                    language: selectedLanguage,
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              t('getStarted'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text(
                          t('footer'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF267A3E),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}



// --------------------------------------------------
// LOGIN SCREEN - JWT AUTHENTICATION
// --------------------------------------------------

class LoginScreen extends StatefulWidget {
  final String language;

  const LoginScreen({
    super.key,
    required this.language,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _isLoggingIn = false;

  String t(String key) =>
      AppText.get(widget.language, key);

  Future<void> _loginFarmer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoggingIn = true;
    });

    try {
      await AuthService.login(
        mobile: _phoneController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FarmerDashboardScreen(
            language: widget.language,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final message = e.toString().replaceFirst(
        'Exception: ',
        '',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingIn = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8F2),
        title: Text(t('login')),
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              primary: true,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),

              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),

                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 450,
                    ),

                    child: Form(
                      key: _formKey,

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          const Icon(
                            Icons.agriculture,
                            size: 75,
                            color: Color(0xFF267A3E),
                          ),

                          const SizedBox(height: 15),

                          Text(
                            t('welcomeBack'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF267A3E),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            '${t('selectedLanguage')}: ${widget.language}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black54,
                            ),
                          ),

                          const SizedBox(height: 35),

                          Text(t('mobile')),
                          const SizedBox(height: 8),

                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,

                            decoration: InputDecoration(
                              hintText: t('enterMobile'),
                              prefixIcon: const Icon(Icons.phone),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),

                            validator: (value) {
                              if (value == null ||
                                  !RegExp(r'^[0-9]{10}$')
                                      .hasMatch(value.trim())) {
                                return t('mobileError');
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 22),

                          Text(t('password')),
                          const SizedBox(height: 8),

                          TextFormField(
                            controller: _passwordController,
                            obscureText: _hidePassword,

                            decoration: InputDecoration(
                              hintText: t('enterPassword'),
                              prefixIcon: const Icon(Icons.lock),

                              suffixIcon: IconButton(
                                icon: Icon(
                                  _hidePassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _hidePassword = !_hidePassword;
                                  });
                                },
                              ),

                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),

                            validator: (value) {
                              if (value == null || value.length < 8) {
                                return t('passwordLengthError');
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 28),

                          SizedBox(
                            height: 55,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF267A3E),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),

                              onPressed: _isLoggingIn
                                  ? null
                                  : _loginFarmer,

                              child: _isLoggingIn
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Text(
                                      t('loginButton'),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          TextButton(
                            onPressed: _isLoggingIn
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            RegistrationScreen(
                                          language: widget.language,
                                        ),
                                      ),
                                    );
                                  },

                            child: Text(
                              t('createAccountLink'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF267A3E),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


// --------------------------------------------------
// REGISTRATION SCREEN
// --------------------------------------------------

class RegistrationScreen extends StatefulWidget {
  final String language;

  const RegistrationScreen({
    super.key,
    required this.language,
  });

  @override
  State<RegistrationScreen> createState() =>
      _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _villageController = TextEditingController();
  final _districtController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _isRegistering = false;

  String t(String key) => AppText.get(widget.language, key);

  // --------------------------------------------------
  // FASTAPI REGISTRATION CONNECTION
  // --------------------------------------------------

  Future<void> _registerFarmer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isRegistering = true;
    });

    try {
      final response = await http
          .post(
            Uri.parse('http://127.0.0.1:8000/auth/register'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'full_name': _nameController.text.trim(),
              'mobile': _phoneController.text.trim(),
              'email': _emailController.text.trim().isEmpty
                  ? null
                  : _emailController.text.trim(),
              'village': _villageController.text.trim(),
              'district': _districtController.text.trim(),
              'password': _passwordController.text,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;

      Map<String, dynamic> responseData = {};

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          responseData = decoded;
        }
      } catch (_) {
        responseData = {};
      }

      if (response.statusCode == 201) {
        final message = responseData['message'] ??
            'Registration successful!';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message.toString()),
            backgroundColor: Colors.green,
          ),
        );

        // Clear fields after successful registration
        _formKey.currentState!.reset();
        _nameController.clear();
        _phoneController.clear();
        _emailController.clear();
        _villageController.clear();
        _districtController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();
      } else {
        final detail = responseData['detail'] ??
            'Registration failed. Please try again.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(detail.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to connect to FarmSetu server. '
            'Please check whether the backend is running.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRegistering = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _villageController.dispose();
    _districtController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  InputDecoration fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.black26),
      ),
    );
  }

  Widget buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          decoration: fieldDecoration(hint, icon).copyWith(
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8F2),
        title: Text(t('registration')),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              primary: true,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.agriculture,
                            size: 75,
                            color: Color(0xFF267A3E),
                          ),

                          const SizedBox(height: 15),

                          Text(
                            t('createAccount'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF267A3E),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            '${t('selectedLanguage')}: ${widget.language}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black54,
                            ),
                          ),

                          const SizedBox(height: 30),

                          buildField(
                            label: t('fullName'),
                            hint: t('enterName'),
                            icon: Icons.person,
                            controller: _nameController,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return t('enterNameError');
                              }
                              if (value.trim().length < 3) {
                                return t('nameLengthError');
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          buildField(
                            label: t('mobile'),
                            hint: t('enterMobile'),
                            icon: Icons.phone,
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null ||
                                  !RegExp(r'^[0-9]{10}$')
                                      .hasMatch(value.trim())) {
                                return t('mobileError');
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          buildField(
                            label: t('email'),
                            hint: t('enterEmail'),
                            icon: Icons.email,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return null;
                              }

                              if (!RegExp(
                                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                              ).hasMatch(value.trim())) {
                                return t('emailError');
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          buildField(
                            label: t('village'),
                            hint: t('enterVillage'),
                            icon: Icons.home,
                            controller: _villageController,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return t('villageError');
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          buildField(
                            label: t('district'),
                            hint: t('enterDistrict'),
                            icon: Icons.location_city,
                            controller: _districtController,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return t('districtError');
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          buildField(
                            label: t('password'),
                            hint: t('enterPassword'),
                            icon: Icons.lock,
                            controller: _passwordController,
                            obscureText: _hidePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _hidePassword = !_hidePassword;
                                });
                              },
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return t('passwordError');
                              }
                              if (value.length < 8) {
                                return t('passwordLengthError');
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          buildField(
                            label: t('confirmPassword'),
                            hint: t('confirmPasswordHint'),
                            icon: Icons.lock_outline,
                            controller: _confirmPasswordController,
                            obscureText: _hideConfirmPassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _hideConfirmPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _hideConfirmPassword =
                                      !_hideConfirmPassword;
                                });
                              },
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return t('confirmError');
                              }
                              if (value != _passwordController.text) {
                                return t('passwordMatchError');
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 30),

                          SizedBox(
                            height: 55,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF267A3E),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),

                              onPressed: _isRegistering
                                  ? null
                              // Connect button to backend
                                  : _registerFarmer,

                              child: _isRegistering
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Text(
                                      t('createButton'),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          TextButton(
                            onPressed: _isRegistering
                                ? null
                                : () {
                                    Navigator.pop(context);
                                  },
                            child: Text(
                              t('alreadyAccount'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF267A3E),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
