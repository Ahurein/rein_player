import 'package:get/get.dart';

import 'translations/de.dart';
import 'translations/en.dart';
import 'translations/es.dart';
import 'translations/fr.dart';
import 'translations/ja.dart';
import 'translations/ko.dart';
import 'translations/ru.dart';
import 'translations/zh_CN.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys {
    // English acts as fallback for keys a translation has not covered yet,
    // while each language file keeps overriding its own entries.
    const english = EnTranslations.translations;
    return {
      'en': english,
      'zh_CN': {...english, ...ZhCnTranslations.translations},
      'ja': {...english, ...JaTranslations.translations},
      'ko': {...english, ...KoTranslations.translations},
      'fr': {...english, ...FrTranslations.translations},
      'de': {...english, ...DeTranslations.translations},
      'es': {...english, ...EsTranslations.translations},
      'ru': {...english, ...RuTranslations.translations},
    };
  }
}