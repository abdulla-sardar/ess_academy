class SchoolsData {
  SchoolsData._();

  // المدن - إقليم كوردستان
  static const List<String> cities = [
    'أربيل', 'السليمانية', 'دهوك', 'حلبجة', 'زاخو', 'رانية', 'كركوك',
    'سوران', 'شقلاوة', 'كويسنجق', 'جمجمال', 'كلار', 'دربنديخان',
  ];

  // الفروع
  static const List<String> branches = ['علمي', 'أدبي'];

  // الأديان (لمادة التربية)
  static const List<String> religions = ['مسلم', 'مسيحي', 'أخرى'];

  // الجنس
  static const List<String> genders = ['ذكر', 'أنثى'];

  // المواد حسب الفرع - صف 12
  // مواد مشتركة لكل الفروع
  static const List<String> commonSubjects = [
    'اللغة العربية', 'اللغة الإنجليزية', 'اللغة الكردية',
  ];

  // مواد الفرع العلمي
  static const List<String> scienceSubjects = [
    'الرياضيات', 'الفيزياء', 'الكيمياء', 'الأحياء',
  ];

  // مواد الفرع الأدبي
  static const List<String> literarySubjects = [
    'التاريخ', 'الجغرافية', 'الاقتصاد', 'علم الاجتماع',
  ];

  // مادة التربية حسب الدين
  static String religionSubject(String religion) {
    switch (religion) {
      case 'مسلم':
        return 'التربية الإسلامية';
      case 'مسيحي':
        return 'التربية المسيحية';
      default:
        return 'التربية الوطنية';
    }
  }

  // إرجاع كل المواد للطالب حسب الفرع والدين
  static List<String> getSubjectsForStudent({required String branch, required String religion}) {
    final subjects = <String>[];
    if (branch == 'علمي') {
      subjects.addAll(scienceSubjects);
    } else {
      subjects.addAll(literarySubjects);
    }
    subjects.addAll(commonSubjects);
    subjects.add(religionSubject(religion));
    return subjects;
  }

  // حساب العمر من تاريخ الميلاد
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  // كل المواد (للمدرس)
  static const List<String> allSubjects = [
    'الرياضيات', 'الفيزياء', 'الكيمياء', 'الأحياء',
    'التاريخ', 'الجغرافية', 'الاقتصاد', 'علم الاجتماع',
    'اللغة العربية', 'اللغة الإنجليزية', 'اللغة الكردية',
    'التربية الإسلامية', 'التربية المسيحية', 'الحاسوب',
  ];

  // المدارس - مصنفة حسب المدينة والنوع
  static const List<Map<String, String>> schools = [
    // أربيل — حكومي
    {'name': 'إعدادية النهرين للبنات', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'إعدادية الأخوة للبنين', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'إعدادية الزهراء للبنات', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'إعدادية جگرخوين المختلطة', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'إعدادية روژئاوا المختلطة', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'إعدادية وارڤان للبنات', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'إعدادية أكيتو', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'ثانوية آمد العربية', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'إعدادية مخيم كاويلان المختلطة', 'city': 'أربيل', 'type': 'حكومي'},
    {'name': 'ثانوية لانا', 'city': 'أربيل', 'type': 'حكومي'},
    // أربيل — أهلي
    {'name': 'مدارس سافا الأهلية', 'city': 'أربيل', 'type': 'أهلي'},
    {'name': 'مدارس هولير الأهلية', 'city': 'أربيل', 'type': 'أهلي'},
    {'name': 'مدرسة أم المعونة الأهلية', 'city': 'أربيل', 'type': 'أهلي'},
    {'name': 'مدارس باز الأهلية', 'city': 'أربيل', 'type': 'أهلي'},
    {'name': 'مدارس روا الأهلية', 'city': 'أربيل', 'type': 'أهلي'},
    {'name': 'مدرسة فادي ماجد الأهلية', 'city': 'أربيل', 'type': 'أهلي'},
    // السليمانية — حكومي
    {'name': 'إعدادية شورش', 'city': 'السليمانية', 'type': 'حكومي'},
    {'name': 'ثانوية ازدهار المختلطة', 'city': 'السليمانية', 'type': 'حكومي'},
    {'name': 'إعدادية فريشته', 'city': 'السليمانية', 'type': 'حكومي'},
    {'name': 'إعدادية برخودان', 'city': 'السليمانية', 'type': 'حكومي'},
    {'name': 'إعدادية أرونا', 'city': 'السليمانية', 'type': 'حكومي'},
    {'name': 'إعدادية حسكة', 'city': 'السليمانية', 'type': 'حكومي'},
    {'name': 'إعدادية قاسم ششو', 'city': 'السليمانية', 'type': 'حكومي'},
    // السليمانية — أهلي
    {'name': 'مدارس يونايتد ساينس الأهلية', 'city': 'السليمانية', 'type': 'أهلي'},
    // دهوك — حكومي
    {'name': 'إعدادية أواز', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية ديرك', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية كاويلان المختلطة', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية باروخ المختلطة', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية التآخي للبنين', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'ثانوية دجلة المختلطة', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية بهادار', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية بيام', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية بسمة', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية شمئيل', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية نصيبين', 'city': 'دهوك', 'type': 'حكومي'},
    {'name': 'إعدادية يسرى', 'city': 'دهوك', 'type': 'حكومي'},
    // دهوك — أهلي
    {'name': 'مدرسة ئاينده الأهلية', 'city': 'دهوك', 'type': 'أهلي'},
  ];

  static List<Map<String, String>> filterSchools({String? city, String? type}) {
    return schools.where((school) {
      final matchCity = city == null || city == 'كل المدن' || school['city'] == city;
      final matchType = type == null || type == 'الكل' || school['type'] == type;
      return matchCity && matchType;
    }).toList();
  }
}
