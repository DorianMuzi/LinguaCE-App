import 'package:flutter/foundation.dart';

import 'locale_controller.dart';

/// Traduit une clé dans la langue d'interface courante.
///
/// [params] permet l'interpolation : `tr('home.streak', {'n': '3'})`
/// remplace `{n}` par `3`. Repli sur le français si la traduction manque.
///
/// Les textes tchétchènes (CE) sont en latin Muziŋ Darr, validés par l'auteur
/// (novembre 2026). Tout nouveau texte CE doit l'être avant publication.
String tr(String key, [Map<String, String>? params]) {
  final lang = localeController.value;
  final entry = _strings[key];
  var s = entry?[lang] ?? entry?['FR'] ?? key;
  if (params != null) {
    params.forEach((k, v) => s = s.replaceAll('{$k}', v));
  }
  return s;
}

/// Toutes les traductions, pour les tests (complétude, script CE).
@visibleForTesting
Map<String, Map<String, String>> get debugAppStrings => _strings;

const Map<String, Map<String, String>> _strings = {
  // ── Navigation ────────────────────────────────────────────────────────────
  'nav.home': {'FR': 'Accueil', 'EN': 'Home', 'RU': 'Главная', 'CE': 'Ċa'},
  'nav.chat': {'FR': 'Chat', 'EN': 'Chat', 'RU': 'Чат', 'CE': 'Q̇amel'},
  'nav.learn': {'FR': 'Apprendre', 'EN': 'Learn', 'RU': 'Учить', 'CE': 'Jamar'},
  'nav.progress':
      {'FR': 'Progrès', 'EN': 'Progress', 'RU': 'Прогресс', 'CE': 'Progress'},
  // Label d'accessibilité + infobulle du bouton profil de l'AppBar.
  'nav.profile':
      {'FR': 'Profil', 'EN': 'Profile', 'RU': 'Профиль', 'CE': 'Profil'},

  // ── Titres d'écran ────────────────────────────────────────────────────────
  'title.chat':
      {'FR': 'Chat IA', 'EN': 'AI Chat', 'RU': 'ИИ-чат', 'CE': 'AI Q̇amel'},
  'title.learn':
      {'FR': 'Apprendre', 'EN': 'Learn', 'RU': 'Учить', 'CE': 'Jamar'},
  'title.progress':
      {'FR': 'Progrès', 'EN': 'Progress', 'RU': 'Прогресс', 'CE': 'Progress'},
  'title.profile':
      {'FR': 'Profil', 'EN': 'Profile', 'RU': 'Профиль', 'CE': 'Profil'},

  // ── Commun ────────────────────────────────────────────────────────────────
  'common.cancel':
      {'FR': 'Annuler', 'EN': 'Cancel', 'RU': 'Отмена', 'CE': 'Voça'},
  'common.save':
      {'FR': 'Enregistrer', 'EN': 'Save', 'RU': 'Сохранить', 'CE': 'Ç̇aġde'},
  'common.close':
      {'FR': 'Fermer', 'EN': 'Close', 'RU': 'Закрыть', 'CE': 'Djaq̇ovla'},
  'common.delete':
      {'FR': 'Effacer', 'EN': 'Delete', 'RU': 'Удалить', 'CE': 'Djadakqa'},
  'common.continue':
      {'FR': 'Continuer', 'EN': 'Continue', 'RU': 'Продолжить', 'CE': 'Djaẋaƶa'},
  'common.retry': {
    'FR': 'Réessayer',
    'EN': 'Retry',
    'RU': 'Повторить',
    'CE': 'Yuxa ġort'
  },
  'common.soon': {
    'FR': 'Bientôt disponible !',
    'EN': 'Coming soon!',
    'RU': 'Скоро!',
    'CE': 'Sixxa xir du!'
  },

  // ── Accueil ───────────────────────────────────────────────────────────────
  'home.greeting_morning':
      {'FR': 'Bonjour', 'EN': 'Good morning', 'RU': 'Доброе утро', 'CE': 'De dika'},
  'home.greeting_afternoon': {
    'FR': 'Bon après-midi',
    'EN': 'Good afternoon',
    'RU': 'Добрый день',
    'CE': 'De dika'
  },
  'home.greeting_evening':
      {'FR': 'Bonsoir', 'EN': 'Good evening', 'RU': 'Добрый вечер', 'CE': 'Süyre dika'},
  'home.streak_days': {
    'FR': '{n} jours consécutifs',
    'EN': '{n} day streak',
    'RU': '{n} дней подряд',
    'CE': '{n} de Roġ'
  },
  'home.streak_keep': {
    'FR': 'Continue comme ça !',
    'EN': 'Keep it up!',
    'RU': 'Так держать!',
    'CE': 'Djaẋa iştta!'
  },
  'home.streak_start': {
    'FR': 'Commence ta série !',
    'EN': 'Start your streak!',
    'RU': 'Начни свою серию!',
    'CE': 'Djadolade!'
  },
  'home.record': {'FR': 'Record', 'EN': 'Record', 'RU': 'Рекорд', 'CE': 'Rekord'},
  'home.quick_actions': {
    'FR': 'Actions rapides',
    'EN': 'Quick actions',
    'RU': 'Быстрые действия',
    'CE': 'Sixa ġullaqaş'
  },
  // CE des clés home.qa_review* / home.qa_practice* : validées par l'auteur
  // (la question pré-remplie a été corrigée par lui).
  'home.qa_review':
      {'FR': 'Réviser', 'EN': 'Review', 'RU': 'Повторить', 'CE': 'Karlayakqa'},
  'home.qa_review_none': {
    'FR': 'Termine d\'abord une leçon',
    'EN': 'Finish a lesson first',
    'RU': 'Сначала пройди урок',
    'CE': 'Ẋalxa cẋa deşar çeqdakqa'
  },
  'home.qa_practice': {
    'FR': 'Pratiquer le mot',
    'EN': 'Practice the word',
    'RU': 'Практиковать слово',
    'CE': 'Doş şardaŋ'
  },
  'home.qa_practice_sub': {
    'FR': '« {w} » avec Naxçi',
    'EN': '"{w}" with Naxçi',
    'RU': '«{w}» с Naxçi',
    'CE': '"{w}" Naxçica'
  },
  // Pré-rempli dans le chat, jamais envoyé sans l'utilisateur.
  'home.qa_practice_prompt': {
    'FR': 'Comment utiliser « {w} » ({m}) dans une phrase simple ?',
    'EN': 'How do I use "{w}" ({m}) in a simple sentence?',
    'RU': 'Как использовать «{w}» ({m}) в простом предложении?',
    'CE': '"{w}" doş yuq̇aẋ doluş, cẋa atta doş-adam yazye.'
  },
  'home.daily_lesson': {
    'FR': 'Leçon du jour',
    'EN': 'Daily lesson',
    'RU': 'Урок дня',
    'CE': 'Taxanlera deşar'
  },
  'home.word_of_day': {
    'FR': 'Mot du jour',
    'EN': 'Word of the day',
    'RU': 'Слово дня',
    'CE': 'Taxanlera doş'
  },
  'home.word_meaning': {
    'FR': '« {m} » — le mot tchétchène du jour.',
    'EN': '"{m}" — today\'s Chechen word.',
    'RU': '«{m}» — чеченское слово дня.',
    'CE': '"{m}" — taxanlera noxçiyŋ doş.'
  },

  // ── Apprendre ─────────────────────────────────────────────────────────────
  'learn.title1': {'FR': 'Apprendre', 'EN': 'Learn', 'RU': 'Учить', 'CE': 'Jamabe'},
  'learn.title2': {
    'FR': 'le tchétchène',
    'EN': 'Chechen',
    'RU': 'чеченский',
    'CE': 'noxçiyŋ mott'
  },
  'learn.path': {
    'FR': 'Parcours d\'apprentissage',
    'EN': 'Learning path',
    'RU': 'Программа обучения',
    'CE': 'Jamaraŋ neq̇'
  },
  'learn.lessons_count': {
    'FR': '{c} / {t} leçons',
    'EN': '{c} / {t} lessons',
    'RU': '{c} / {t} уроков',
    'CE': '{c} / {t} deşar'
  },
  'learn.completed': {
    'FR': 'complétées',
    'EN': 'completed',
    'RU': 'завершено',
    'CE': 'çeqdäxna'
  },
  'learn.beginner':
      {'FR': 'Débutant', 'EN': 'Beginner', 'RU': 'Новичок', 'CE': 'Dolalurg'},
  'learn.finished':
      {'FR': 'Terminé', 'EN': 'Finished', 'RU': 'Завершено', 'CE': 'Çeqdälla'},
  'learn.in_progress':
      {'FR': 'EN COURS', 'EN': 'IN PROGRESS', 'RU': 'В ПРОЦЕССЕ', 'CE': 'DJAXO'},
  'learn.exercises_count': {
    'FR': '{c}/{t} exercices',
    'EN': '{c}/{t} exercises',
    'RU': '{c}/{t} упражнений',
    'CE': '{c}/{t} bolx'
  },
  'learn.start':
      {'FR': 'Commencer', 'EN': 'Start', 'RU': 'Начать', 'CE': 'Djadolo'},
  'learn.review':
      {'FR': 'Revoir', 'EN': 'Review', 'RU': 'Повторить', 'CE': 'Yuxa ẋaƶa'},

  // ── Progrès ───────────────────────────────────────────────────────────────
  'progress.title':
      {'FR': 'Mes progrès', 'EN': 'My progress', 'RU': 'Мой прогресс', 'CE': 'Saŋ progress'},
  'progress.this_week': {
    'FR': 'Cette semaine',
    'EN': 'This week',
    'RU': 'На этой неделе',
    'CE': 'Hoqu k̇iranna'
  },
  'progress.week_xp': {
    'FR': 'cette semaine',
    'EN': 'this week',
    'RU': 'за неделю',
    'CE': 'hoqu k̇iranna'
  },
  'progress.league':
      {'FR': 'Ligue {l}', 'EN': 'League {l}', 'RU': 'Лига {l}', 'CE': 'Liga {l}'},
  // Les 5 ligues culturelles (Loup → Aigle → Mouflon → Cheval → Faucon).
  // CE : Borz (борз), Ärzu (аьрзу), Melkaŋ (мелкан ; accent tonique sur la
  // dernière syllabe), Govr (говр), Leça (леча = faucon). Melkaŋ et Leça
  // validés par l'auteur.
  'league.loup': {'FR': 'Loup', 'EN': 'Wolf', 'RU': 'Волк', 'CE': 'Borz'},
  'league.aigle': {'FR': 'Aigle', 'EN': 'Eagle', 'RU': 'Орёл', 'CE': 'Ärzu'},
  'league.mouflon':
      {'FR': 'Mouflon', 'EN': 'Mouflon', 'RU': 'Муфлон', 'CE': 'Melkaŋ'},
  'league.cheval': {'FR': 'Cheval', 'EN': 'Horse', 'RU': 'Конь', 'CE': 'Govr'},
  'league.faucon':
      {'FR': 'Faucon', 'EN': 'Falcon', 'RU': 'Сокол', 'CE': 'Leça'},
  // ── Onboarding (premier lancement) ────────────────────────────────────
  // CE : tout validé par l'auteur (nov. 2026). Les textes CE sont plus
  // courts que le FR, c'est voulu.
  'onb.next':
      // Bouton d'action (« avancer »), pas une étiquette : Djaẋaƶa. Pour un
      // simple libellé Suivant/Précédent, l'auteur recommande Ṫäẋägara.
      {'FR': 'Suivant', 'EN': 'Next', 'RU': 'Далее', 'CE': 'Djaẋaƶa'},
  'onb.back': {'FR': 'Retour', 'EN': 'Back', 'RU': 'Назад', 'CE': 'Yuxa'},
  'onb.start':
      {'FR': "C'est parti", 'EN': "Let's go", 'RU': 'Начать', 'CE': 'Dola'},
  'onb.p1_title':
      {'FR': 'Pkharmat', 'EN': 'Pkharmat', 'RU': 'Пхармат', 'CE': 'Pẋarmat'},
  'onb.p1_body': {
    'FR': 'Enchaîné sur le mont Bashlam pour avoir offert le feu aux hommes, '
        "il t'invite à raviver sa flamme — un mot à la fois.",
    'EN': 'Chained on Mount Bashlam for giving fire to humankind, he invites '
        'you to rekindle his flame — one word at a time.',
    'RU': 'Прикованный к горе Башлам за то, что подарил людям огонь, он зовёт '
        'тебя вновь разжечь его пламя — слово за словом.',
    'CE': 'Pẋarmataŋ ċe yuxa lataye — doş-doş.'
  },
  'onb.p2_title': {
    'FR': 'Naxçi, ton guide',
    'EN': 'Naxçi, your guide',
    'RU': 'Naxçi, твой проводник',
    'CE': 'Naxçi, ẋaŋ neq̇goyturg'
  },
  'onb.p2_body': {
    'FR': "Pose-moi tes questions quand tu veux : je t'explique, je te "
        "corrige et je t'accompagne.",
    'EN': "Ask me anything, any time: I'll explain, correct you and walk "
        'with you.',
    'RU': 'Задавай мне вопросы когда угодно: я объясню, поправлю и буду рядом.',
    'CE': 'Xattarş xattal: asa qeto a, nisdo a, ẋöca lela a.'
  },
  'onb.p3_title': {
    'FR': 'Ton niveau',
    'EN': 'Your level',
    'RU': 'Твой уровень',
    'CE': 'Ẋaŋ ṫeġa'
  },
  'onb.p3_body': {
    'FR': 'Naxçi adapte ses explications à ton niveau. Tu pourras le changer '
        'dans ton profil.',
    'EN': 'Naxçi adapts his explanations to your level. You can change it in '
        'your profile.',
    'RU': 'Naxçi подстраивает объяснения под твой уровень. Его можно изменить '
        'в профиле.',
    'CE': 'Naxçis ẋaŋ ṫeġane ẋäƶƶina qetor du.'
  },
  'onb.lvl.beginner': {
    'FR': 'Débutant',
    'EN': 'Beginner',
    'RU': 'Начинающий',
    'CE': 'Dolalurg'
  },
  'onb.lvl.beginner_desc': {
    'FR': 'Je découvre le tchétchène',
    'EN': "I'm new to Chechen",
    'RU': 'Я только начинаю',
    'CE': 'Noxçiyŋ mott kerla bu suna'
  },
  'onb.lvl.intermediate': {
    'FR': 'Intermédiaire',
    'EN': 'Intermediate',
    'RU': 'Средний',
    'CE': 'Yukq̇era'
  },
  'onb.lvl.intermediate_desc': {
    'FR': 'Je connais quelques mots',
    'EN': 'I know a few words',
    'RU': 'Я знаю несколько слов',
    'CE': 'Cẋayolu deşnaş xäa suna'
  },
  'onb.lvl.advanced': {
    'FR': 'Avancé',
    'EN': 'Advanced',
    'RU': 'Продвинутый',
    'CE': 'Qiəna'
  },
  'onb.lvl.advanced_desc': {
    'FR': 'Je veux me perfectionner',
    'EN': 'I want to improve',
    'RU': 'Хочу совершенствоваться',
    'CE': 'Suna qiŋ a dika jamo läa'
  },
  'onb.p4_title': {
    'FR': 'Rappel quotidien',
    'EN': 'Daily reminder',
    'RU': 'Ежедневное напоминание',
    'CE': 'Diynaẋ cq̇a daga daiytar'
  },
  'onb.p4_body': {
    'FR': "Un petit rappel le soir, si tu n'as pas encore pratiqué, pour "
        'garder ta série. Tu pourras le changer dans ton profil.',
    'EN': "A gentle evening reminder, if you haven't practised yet, to keep "
        'your streak. You can change it in your profile.',
    'RU': 'Вечернее напоминание, если ты ещё не занимался, чтобы сохранить '
        'серию. Его можно изменить в профиле.',
    'CE': 'Süyranna 19:00 saẋteẋ daga daiyta.'
  },
  'onb.p4_switch': {
    'FR': 'Me rappeler à 19 h',
    'EN': 'Remind me at 7 pm',
    'RU': 'Напоминать в 19:00',
    'CE': 'Daga daiyta'
  },
  // ── Âge ───────────────────────────────────────────────────────────────
  // CE de l'auteur (2026-12-19), convertis en latin par le moteur CLS.
  'age.title': {
    'FR': 'Ta date de naissance',
    'EN': 'Your date of birth',
    'RU': 'Дата твоего рождения',
    'CE': 'Ẋaŋ dünençu dalaraŋ teraẋ',
  },
  'age.why': {
    'FR': "Pour adapter LinguaCE à ton âge. Seuls le mois et l'année sont enregistrés.",
    'EN': 'To adapt LinguaCE to your age. Only the month and year are stored.',
    'RU': 'Чтобы LinguaCE подходила твоему возрасту. Сохраняются только месяц и год.',
    'CE': 'LinguaCE ẋaŋ xenaca niysa djahotton. Butt a, şo a beŋ dja ca yazdo.',
  },
  'age.month': {'FR': 'Mois', 'EN': 'Month', 'RU': 'Месяц', 'CE': 'Butt'},
  'age.year': {'FR': 'Année', 'EN': 'Year', 'RU': 'Год', 'CE': 'Şo'},
  'age.confirm': {
    'FR': 'Né(e) en {m}/{y} ? Cette réponse ne pourra pas être modifiée.',
    'EN': "Born {m}/{y}? You won't be able to change this answer.",
    'RU': 'Дата рождения: {m}/{y}? Этот ответ нельзя будет изменить.',
    'CE': '{m}/{y} — ẋaŋ teraẋ duy? Hara ƶop xiyca yiş xir yac.',
  },
  'age.error': {
    'FR': 'Enregistrement impossible. Vérifie ta connexion et réessaie.',
    'EN': "Couldn't save. Check your connection and try again.",
    'RU': 'Не удалось сохранить. Проверь соединение и попробуй снова.',
    'CE': 'Djayazdaŋ yiş ca xilira. Ẋaŋ üyr talliy, yuxa ẋaƶa.',
  },
  'age.blocked_title': {
    'FR': 'À bientôt',
    'EN': 'See you later',
    'RU': 'До встречи',
    'CE': 'Kestta gur du',
  },
  'age.blocked': {
    'FR': 'LinguaCE est réservée aux personnes de 13 ans et plus.',
    'EN': 'LinguaCE is for people aged 13 and over.',
    'RU': 'LinguaCE предназначена для людей от 13 лет.',
    'CE': 'LinguaCE 13 şo qäçnaçu a, cul bakqiyçu a naxana lerina yu.',
  },
  'age.delete': {
    'FR': 'Supprimer mon compte',
    'EN': 'Delete my account',
    'RU': 'Удалить мой аккаунт',
    'CE': 'Saŋ djayazdar djadakqa',
  },
  'age.delete_confirm': {
    'FR': 'Ton compte et toutes ses données seront effacés définitivement.',
    'EN': 'Your account and all its data will be permanently deleted.',
    'RU': 'Твой аккаунт и все его данные будут удалены безвозвратно.',
    'CE': 'Ẋaŋ djayazdar a, cünaŋ yerrige a xaamaş a guttarenna a djaboxur bu.',
  },
  'age.delete_failed': {
    'FR': 'Suppression impossible. Vérifie ta connexion et réessaie.',
    'EN': "Couldn't delete. Check your connection and try again.",
    'RU': 'Не удалось удалить. Проверь соединение и попробуй снова.',
    'CE': 'Djadakqa yiş ca xilira. Ẋaŋ üyr talliy, yuxa ẋaƶa.',
  },
  'age.naxci_locked': {
    'FR': 'Naxçi est disponible à partir de 15 ans. Les leçons et le dictionnaire restent ouverts.',
    'EN': 'Naxçi is available from age 15. Lessons and the dictionary stay open.',
    'RU': 'Naxçi доступен с 15 лет. Уроки и словарь остаются открытыми.',
    'CE': 'Naxçi 15 şarera düyna ṫeqaçaluş yu. Urokaş a, doşam a sẋayillina yüsu.',
  },

  // ── Signaler une erreur de contenu ────────────────────────────────────
  // CE validés par l'auteur : Ġalat xaam be, Transliteraci, Djadaxiyta,
  // Barkalla xaam qäçna, Goçe, Qiŋ (sans point), Kommentari (tout validé).
  'report.title': {
    'FR': 'Signaler une erreur',
    'EN': 'Report an error',
    'RU': 'Сообщить об ошибке',
    'CE': 'Ġalat xaam be'
  },
  'report.cat_translit': {
    'FR': 'Translittération',
    'EN': 'Transliteration',
    'RU': 'Транслитерация',
    'CE': 'Transliteraci'
  },
  'report.cat_translation': {
    'FR': 'Traduction',
    'EN': 'Translation',
    'RU': 'Перевод',
    'CE': 'Goçe'
  },
  'report.cat_other':
      {'FR': 'Autre', 'EN': 'Other', 'RU': 'Другое', 'CE': 'Qiŋ'},
  // Réponses de Naxçi. CE des deux motifs : auteur, 2026-12-19.
  'report.cat_inappropriate': {
    'FR': 'Contenu inapproprié',
    'EN': 'Inappropriate content',
    'RU': 'Неприемлемый контент',
    'CE': 'Megar docu çulacam',
  },
  'report.cat_wrong': {'FR': 'Erreur', 'EN': 'Mistake', 'RU': 'Ошибка', 'CE': 'Ġalat'},
  'report.chat_thanks': {
    'FR': 'Merci ! Ton signalement a été envoyé.',
    'EN': 'Thanks! Your report was sent.',
    'RU': 'Спасибо! Твоё сообщение отправлено.',
    'CE': 'Barkalla, xaam qäçna.'
  },
  'report.comment_hint': {
    'FR': 'Ce qui ne va pas (facultatif)',
    'EN': "What's wrong (optional)",
    'RU': 'Что не так (необязательно)',
    'CE': 'Kommentari'
  },
  'report.send':
      {'FR': 'Envoyer', 'EN': 'Send', 'RU': 'Отправить', 'CE': 'Djadaxiyta'},
  'report.thanks': {
    'FR': "Merci ! Ton signalement aide à corriger le tchétchène de l'app.",
    'EN': "Thanks! Your report helps fix the app's Chechen.",
    'RU': 'Спасибо! Твоё сообщение помогает исправить чеченский в приложении.',
    'CE': 'Barkalla, xaam qäçna.'
  },
  'report.failed': {
    'FR': 'Envoi impossible. Vérifie ta connexion et réessaie.',
    'EN': "Couldn't send. Check your connection and try again.",
    'RU': 'Не удалось отправить. Проверь соединение и попробуй снова.',
    'CE': 'ġalat xilla. Yuxa ġort.'
  },
  'set.level': {
    'FR': "Niveau d'apprentissage",
    'EN': 'Learning level',
    'RU': 'Уровень обучения',
    'CE': 'Ṫeġa'
  },
  'progress.stats': {
    'FR': 'Mes statistiques',
    'EN': 'My stats',
    'RU': 'Моя статистика',
    'CE': 'Saŋ statistika'
  },
  'progress.empty_league': {
    'FR': 'Aucun classement pour l\'instant.',
    'EN': 'No ranking yet.',
    'RU': 'Пока нет рейтинга.',
    'CE': 'Hinca classement yac.'
  },
  'stat.streak': {'FR': 'SÉRIE', 'EN': 'STREAK', 'RU': 'СЕРИЯ', 'CE': 'Roġ'},
  'stat.xp_total':
      {'FR': 'XP TOTAL', 'EN': 'TOTAL XP', 'RU': 'ВСЕГО XP', 'CE': 'Yerrig XP'},
  'stat.level': {'FR': 'NIVEAU', 'EN': 'LEVEL', 'RU': 'УРОВЕНЬ', 'CE': 'Ṫeġa'},
  'stat.lessons':
      {'FR': 'LEÇONS', 'EN': 'LESSONS', 'RU': 'УРОКИ', 'CE': 'DEŞARŞ'},

  // ── Profil ────────────────────────────────────────────────────────────────
  'profile.edit_name': {
    'FR': 'Modifier le nom',
    'EN': 'Edit name',
    'RU': 'Изменить имя',
    'CE': 'Ċe ẋaşdo'
  },
  'profile.username': {
    'FR': 'Nom d\'utilisateur',
    'EN': 'Username',
    'RU': 'Имя пользователя',
    'CE': 'Deq̇aşxoçuŋ ċe'
  },
  'profile.logout_q': {
    'FR': 'Se déconnecter ?',
    'EN': 'Log out?',
    'RU': 'Выйти?',
    'CE': 'Aravala?'
  },
  'profile.logout_desc': {
    'FR': 'Tu devras te reconnecter pour accéder à ton profil.',
    'EN': 'You\'ll need to sign in again to access your profile.',
    'RU': 'Нужно будет войти снова, чтобы открыть профиль.',
    'CE': 'Profile da hotta yuxa çuvala deza ẋuna.'
  },
  'profile.logout': {
    'FR': 'Déconnecter',
    'EN': 'Log out',
    'RU': 'Выйти',
    'CE': 'Aravala'
  },
  'profile.logout_btn': {
    'FR': 'Se déconnecter',
    'EN': 'Log out',
    'RU': 'Выйти',
    'CE': 'Aravala'
  },
  // Suppression de compte. CE à fournir par l'auteur (repli sur le FR).
  'account.delete': {
    'FR': 'Supprimer mon compte',
    'EN': 'Delete my account',
    'RU': 'Удалить аккаунт',
    'CE': 'Saŋ djayazdar djadakqa',
  },
  'account.delete_q': {
    'FR': 'Supprimer ton compte ?',
    'EN': 'Delete your account?',
    'RU': 'Удалить аккаунт?',
    'CE': 'Ẋaŋ akkaunt djayakqiy?',
  },
  'account.delete_desc': {
    'FR': 'Ton compte et tes données sont effacés pour de bon : profil, XP et '
        'série, progression, historique de chat, mots proposés, signalements '
        'et, si tu en as fait, tes enregistrements audio. C\'est impossible à '
        'annuler.',
    'EN': 'Your account and data are permanently erased: profile, XP and '
        'streak, progress, chat history, suggested words, reports and, if you '
        'made any, your audio recordings. This cannot be undone.',
    'RU': 'Аккаунт и данные будут удалены навсегда: профиль, XP и серия, '
        'прогресс, история чата, предложенные слова, сообщения об ошибках и, '
        'если они есть, твои аудиозаписи. Отменить это нельзя.',
    'CE': 'Ẋaŋ akkaunt a, xaamaş a guttarenna djadayina xir bu: profil, XP a, roġe a, qiam, çataŋ istori, qovdiyna deşnaş, arzaş a, nagaẋ ẋöga däẋneẋ, ẋaŋ audio-djayazdarş a. Iza yuxadakqa yiş yac.',
  },
  'account.delete_ack': {
    'FR': 'Je comprends que c\'est définitif.',
    'EN': 'I understand this is permanent.',
    'RU': 'Я понимаю, что это навсегда.',
    'CE': 'Suna qeta, iza guttarenna duyla.',
  },
  'account.delete_failed': {
    'FR': 'La suppression n\'a pas abouti. Vérifie ta connexion et réessaie.',
    'EN': 'The deletion did not go through. Check your connection and try '
        'again.',
    'RU': 'Не удалось удалить. Проверь подключение и попробуй ещё раз.',
    'CE': 'Djadakqa yiş ca xilira. Ẋaŋ üyr talliy, yuxa ẋaƶa.',
  },
  'account.deleted': {
    'FR': 'Ton compte a été supprimé.',
    'EN': 'Your account has been deleted.',
    'RU': 'Твой аккаунт удалён.',
    'CE': 'Ẋaŋ akkaunt djayäkqina.',
  },
  'profile.days': {'FR': 'jours', 'EN': 'days', 'RU': 'дней', 'CE': 'de'},
  'profile.day': {'FR': 'jour', 'EN': 'day', 'RU': 'день', 'CE': 'de'},
  // Notification de rappel quotidien (tâche #1) — texte fixé au moment de
  // la planification, dans la langue d'interface courante.
  // CE : uniquement des groupes nominaux déjà attestés ailleurs dans ce
  // fichier (Roġ, noxçiyŋ mott, Jamaraŋ neq̇) — aucune conjugaison inventée.
  'notif.reminder_title': {
    'FR': 'Continue ta série ! 🔥',
    'EN': 'Keep your streak going! 🔥',
    'RU': 'Не теряй свою серию! 🔥',
    'CE': 'Roġ 🔥'
  },
  'notif.reminder_body': {
    'FR': 'Prends 2 minutes pour pratiquer ton tchétchène aujourd\'hui.',
    'EN': 'Take 2 minutes to practice your Chechen today.',
    'RU': 'Удели 2 минуты изучению чеченского сегодня.',
    'CE': 'Noxçiyŋ mott jamaraŋ neq̇.'
  },
  'set.notifications': {
    'FR': 'Notifications',
    'EN': 'Notifications',
    'RU': 'Уведомления',
    'CE': 'Xaamaş'
  },
  // CE : reprend err.generic verbatim (sûr) plutôt que de composer une
  // phrase dont l'accord de classe avec "Xaamaş" n'est pas vérifiable.
  'set.notifications_denied': {
    'FR': 'Autorisation refusée — active les notifications dans les réglages du téléphone.',
    'EN': 'Permission denied — enable notifications in your phone settings.',
    'RU': 'Разрешение отклонено — включите уведомления в настройках телефона.',
    'CE': 'ġalat xilla. Yuxa ġort.'
  },
  'set.interface_lang': {
    'FR': 'Langue de l\'interface',
    'EN': 'Interface language',
    'RU': 'Язык интерфейса',
    'CE': 'Interfaceaŋ mott'
  },
  // Écriture du tchétchène (latin / cyrillique). CE transmis par l'auteur le
  // 2026-12-18 (latin par CLS). « script.desc » reste à fournir (repli sur le FR).
  'set.script': {
    'FR': 'Écriture du tchétchène',
    'EN': 'Chechen script',
    'RU': 'Чеченская письменность',
    'CE': 'Noxçiyŋ yozanaŋ kep',
  },
  'script.desc': {
    'FR': 'L\'écriture dans laquelle Naxçi t\'écrit le tchétchène.',
    'EN': 'The script Naxçi uses to write Chechen to you.',
    'RU': 'Письменность, которой Naxçi пишет тебе по-чеченски.',
    'CE': 'Naxçi ẋuna noxçiyŋ mott yazbeş yolu yozanaŋ kep.',
  },
  'script.latin': {
    'FR': 'Latin',
    'EN': 'Latin',
    'RU': 'Латиница',
    'CE': 'Latiniyŋ',
  },
  'script.cyrillic': {
    'FR': 'Cyrillique',
    'EN': 'Cyrillic',
    'RU': 'Кириллица',
    'CE': 'Kirillicaŋ',
  },
  'script.selected': {
    'FR': '{script} sélectionné',
    'EN': '{script} selected',
    'RU': 'Выбрана {script}',
    'CE': '{script} xarƶiyna',
  },
  'set.privacy': {
    'FR': 'Confidentialité',
    'EN': 'Privacy',
    'RU': 'Конфиденциальность',
    'CE': 'Q̇aylaxalla'
  },
  // Textes longs : CE rédigé en cyrillique, latin Dico3, validé par l'auteur
  // le 2026-11-21. Date de naissance et seuil de 15 ans : auteur, 2026-12-19.
  'set.privacy_body': {
    'FR': 'Ce que LinguaCE enregistre :\n'
        '• ton compte (adresse e-mail) et ton profil : pseudo, XP, niveau, '
        'série, ligue ;\n'
        '• ta progression dans les leçons ;\n'
        '• ton historique de chat avec Naxçi (efface-le depuis le chat, '
        'icône corbeille) ;\n'
        '• le mois et l\'année de ta naissance ;\n'
        '• les erreurs et les réponses que tu signales.\n\n'
        'Tes messages à Naxçi sont transmis à Claude (Anthropic) pour '
        'générer les réponses.\n\n'
        'À partir de 15 ans, ton pseudo et ton XP apparaissent dans le '
        'classement.\n\n'
        'Langue, thème, niveau et rappels restent sur ton appareil.\n\n'
        'Une question ? Écris-nous sur Discord : discord.gg/yaAajkzwBe',
    'EN': 'What LinguaCE stores:\n'
        '• your account (email address) and profile: username, XP, level, '
        'streak, league;\n'
        '• your lesson progress;\n'
        '• your chat history with Naxçi (clear it from the chat, trash '
        'icon);\n'
        '• the month and year of your birth;\n'
        '• the errors and replies you report.\n\n'
        'Your messages to Naxçi are sent to Claude (Anthropic) to generate '
        'the replies.\n\n'
        'From age 15, your username and XP appear on the leaderboard.\n\n'
        'Language, theme, level and reminders stay on your device.\n\n'
        'Any question? Reach us on Discord: discord.gg/yaAajkzwBe',
    'RU': 'Что хранит LinguaCE:\n'
        '• твой аккаунт (адрес эл. почты) и профиль: имя, XP, уровень, '
        'серия, лига;\n'
        '• твой прогресс в уроках;\n'
        '• история чата с Naxçi (её можно удалить в чате, значок корзины);\n'
        '• месяц и год твоего рождения;\n'
        '• ошибки и ответы, о которых ты сообщаешь.\n\n'
        'Твои сообщения Naxçi передаются Claude (Anthropic) для создания '
        'ответов.\n\n'
        'С 15 лет твоё имя и XP видны в рейтинге.\n\n'
        'Язык, тема, уровень и напоминания остаются на твоём устройстве.\n\n'
        'Вопросы? Пиши нам в Discord: discord.gg/yaAajkzwBe',
    'CE': 'LinguaCE-s ç̇aġdo:\n'
        '• ẋaŋ akkaunt (elektronni poşt) a, ẋaŋ profil a: ċe, XP, ṫeġa, '
        'roġ, liga;\n'
        '• deşarşkara ẋaŋ progress;\n'
        '• Naxçica xilla ẋaŋ q̇amel (Q̇ameleẋ djadaqa yiş yu, korzinaŋ '
        'ikonka);\n'
        '• vina butt a, şo a;\n'
        '• aẋ xaam bina ġalataş.\n\n'
        'Naxçiga yazdina ẋaŋ xaamaş Claude-ga (Anthropic) djadaxiyto, '
        'ƶöpaş qolla.\n\n'
        '15 şarera düyna, ẋaŋ ċe a, ẋaŋ XP a reytingeẋ goytu.\n\n'
        'Mott, tema, ṫeġa, daga daytar ẋaŋ telefoneẋ düsu.\n\n'
        'Xattar duy? Discord-eẋ yazde txuna: discord.gg/yaAajkzwBe',
  },
  // CE de l'auteur (2026-12-19).
  'set.licenses': {
    'FR': 'Licences',
    'EN': 'Licenses',
    'RU': 'Лицензии',
    'CE': 'Licenzeş',
  },
  'set.help': {
    'FR': 'Aide & Support',
    'EN': 'Help & Support',
    'RU': 'Помощь',
    'CE': 'Ġönna'
  },
  'set.help_body': {
    'FR': 'Une question sur le tchétchène ? Pose-la à Naxçi, dans l\'onglet '
        'Chat.\n\n'
        'Un mot mal traduit ou mal transcrit ? Dans une leçon, touche le '
        'drapeau pour le signaler.\n\n'
        'Un bug, une idée ? Rejoins la communauté :\n'
        'Discord : discord.gg/yaAajkzwBe\n'
        'Instagram : @lingua_ce',
    'EN': 'A question about Chechen? Ask Naxçi in the Chat tab.\n\n'
        'A word badly translated or transliterated? In a lesson, tap the '
        'flag to report it.\n\n'
        'A bug, an idea? Join the community:\n'
        'Discord: discord.gg/yaAajkzwBe\n'
        'Instagram: @lingua_ce',
    'RU': 'Вопрос о чеченском? Задай его Naxçi во вкладке «Чат».\n\n'
        'Слово переведено или транслитерировано неверно? В уроке нажми на '
        'флажок, чтобы сообщить.\n\n'
        'Ошибка, идея? Присоединяйся к сообществу:\n'
        'Discord: discord.gg/yaAajkzwBe\n'
        'Instagram: @lingua_ce',
    'CE': 'Noxçiyŋ mattax xattar duy? Naxçiga xatta, «Q̇amel» deq̇eẋ.\n\n'
        'Doş niysa ca goçdina ya ca yazdina? Deşareẋ bayraq ṫetajae, '
        'xaam be.\n\n'
        'Ġalat, kerla oyla? Txaŋ yuq̇aralle djaqeta:\n'
        'Discord: discord.gg/yaAajkzwBe\n'
        'Instagram: @lingua_ce',
  },

  // ── Menu latéral (drawer) ─────────────────────────────────────────────────
  'drawer.tagline': {
    'FR': 'Apprendre le tchétchène',
    'EN': 'Learn Chechen',
    'RU': 'Учить чеченский',
    'CE': 'Noxçiyŋ mott jamabe'
  },
  'drawer.home': {'FR': 'Accueil', 'EN': 'Home', 'RU': 'Главная', 'CE': 'Ċa'},
  'drawer.about':
      {'FR': 'À propos', 'EN': 'About', 'RU': 'О приложении', 'CE': 'Lerina'},
  'drawer.theme': {
    'FR': 'Thème sombre',
    'EN': 'Dark theme',
    'RU': 'Тёмная тема',
    'CE': 'Järƶa tema'
  },
  'drawer.share': {
    'FR': 'Partager l\'app',
    'EN': 'Share the app',
    'RU': 'Поделиться',
    'CE': 'App djadakqa'
  },
  'drawer.profile_meta': {
    'FR': '{emoji} Niveau {l} · Ligue {league}',
    'EN': '{emoji} Level {l} · {league} League',
    'RU': '{emoji} Уровень {l} · Лига {league}',
    'CE': '{emoji} Ṫeġa {l} · Liga {league}'
  },
  'about.version':
      {'FR': 'Version 1.0.0', 'EN': 'Version 1.0.0', 'RU': 'Версия 1.0.0', 'CE': 'Version 1.0.0'},
  'about.desc': {
    'FR':
        'LinguaCE est une application mobile d\'apprentissage de la langue tchétchène (нохчийн мотт) assistée par intelligence artificielle.',
    'EN':
        'LinguaCE is a mobile app for learning the Chechen language (нохчийн мотт), powered by artificial intelligence.',
    'RU':
        'LinguaCE — мобильное приложение для изучения чеченского языка (нохчийн мотт) с помощью искусственного интеллекта.',
    'CE':
        'LinguaCE — noxçiyŋ mott jamabaŋ mobiltelefonaŋ programma yu, AI ġönca.'
  },
  'about.made': {
    'FR': 'Développée avec ❤️ pour préserver et diffuser la langue tchétchène.',
    'EN': 'Built with ❤️ to preserve and spread the Chechen language.',
    'RU': 'Сделано с ❤️, чтобы сохранять и распространять чеченский язык.',
    'CE': 'Noxçiyŋ mott lardaŋ ❤️-ca yina.'
  },
  'lang.selected': {
    'FR': '{lang} sélectionné',
    'EN': '{lang} selected',
    'RU': 'Выбран {lang}',
    'CE': '{lang} xärƶina'
  },

  // ── Chat ──────────────────────────────────────────────────────────────────
  // Infobulles (remplacent celles de Flutter, toujours en anglais faute de
  // traductions Material chargées). CE validé par l'auteur le 2026-11-21.
  'nav.menu': {
    'FR': 'Ouvrir le menu',
    'EN': 'Open menu',
    'RU': 'Открыть меню',
    'CE': 'Menyu sẋadella'
  },
  'common.back':
      {'FR': 'Retour', 'EN': 'Back', 'RU': 'Назад', 'CE': 'Yuxa'},
  // ── Dictionnaire (LinguaCE Core) ───────────────────────────────────────
  // CE validé par l'auteur le 2026-11-21, termes grammaticaux compris.
  'dict.title': {
    'FR': 'Dictionnaire',
    'EN': 'Dictionary',
    'RU': 'Словарь',
    'CE': 'Doşam'
  },
  'dict.search_hint': {
    'FR': 'Un mot en tchétchène ou en français',
    'EN': 'A word in Chechen or English',
    'RU': 'Слово на чеченском или русском',
    'CE': 'Doş laxa'
  },
  'dict.empty': {
    'FR': 'Aucun mot trouvé',
    'EN': 'No word found',
    'RU': 'Слово не найдено',
    'CE': 'Doş ca kariyra'
  },
  'dict.count': {
    'FR': '{n} mots',
    'EN': '{n} words',
    'RU': 'Слов: {n}',
    'CE': '{n} deşnaş'
  },
  'dict.class': {
    'FR': 'Classe {c}',
    'EN': 'Class {c}',
    'RU': 'Класс {c}',
    'CE': 'Klass {c}'
  },
  'pos.noun': {'FR': 'Nom', 'EN': 'Noun', 'RU': 'Существительное', 'CE': 'Ċerdoş'},
  'pos.verb': {'FR': 'Verbe', 'EN': 'Verb', 'RU': 'Глагол', 'CE': 'Xandoş'},
  'pos.adjective': {
    'FR': 'Adjectif',
    'EN': 'Adjective',
    'RU': 'Прилагательное',
    'CE': 'Bilgaldoş'
  },
  'pos.adverb':
      {'FR': 'Adverbe', 'EN': 'Adverb', 'RU': 'Наречие', 'CE': 'Kucdoş'},
  'pos.pronoun': {
    'FR': 'Pronom',
    'EN': 'Pronoun',
    'RU': 'Местоимение',
    'CE': 'Ċermetdoş'
  },
  'pos.numeral': {
    'FR': 'Numéral',
    'EN': 'Numeral',
    'RU': 'Числительное',
    'CE': 'Teraẋdoş'
  },
  'pos.postposition': {
    'FR': 'Postposition',
    'EN': 'Postposition',
    'RU': 'Послелог',
    'CE': 'Deşṫäẋenca'
  },
  'pos.conjunction': {
    'FR': 'Conjonction',
    'EN': 'Conjunction',
    'RU': 'Союз',
    'CE': 'Xutturg'
  },
  'pos.particle':
      {'FR': 'Particule', 'EN': 'Particle', 'RU': 'Частица', 'CE': 'Daq̇alg'},
  'pos.interjection': {
    'FR': 'Interjection',
    'EN': 'Interjection',
    'RU': 'Междометие',
    'CE': 'Aydardoş'
  },
  'pos.phrase': {
    'FR': 'Expression',
    'EN': 'Phrase',
    'RU': 'Выражение',
    // алар : tournure figée, locution — le sens des entrées « phrase » du
    // lexique (formules de politesse, questions toutes faites). Auteur,
    // 2026-11-21.
    'CE': 'Alar'
  },

  // ── Nouveau mot de passe (lien de réinitialisation, tâche #4) ──────────
  // CE validé par l'auteur le 2026-11-21.
  'reset.title': {
    'FR': 'Nouveau mot de passe',
    'EN': 'New password',
    'RU': 'Новый пароль',
    'CE': 'Kerla doġanaŋ doş'
  },
  'reset.subtitle': {
    'FR': 'Choisis un nouveau mot de passe pour ton compte.',
    'EN': 'Choose a new password for your account.',
    'RU': 'Выбери новый пароль для своего аккаунта.',
    'CE': 'Ẋaŋ akkauntna kerla doġanaŋ doş qolla.'
  },
  'reset.password': {
    'FR': 'Nouveau mot de passe',
    'EN': 'New password',
    'RU': 'Новый пароль',
    'CE': 'Kerla doġanaŋ doş'
  },
  'reset.confirm': {
    'FR': 'Confirmer le mot de passe',
    'EN': 'Confirm password',
    'RU': 'Подтвердить пароль',
    'CE': 'Doġanaŋ doş ç̇aġde'
  },
  'reset.show': {
    'FR': 'Afficher le mot de passe',
    'EN': 'Show password',
    'RU': 'Показать пароль',
    'CE': 'Doġanaŋ doş gayta'
  },
  'reset.hide': {
    'FR': 'Masquer le mot de passe',
    'EN': 'Hide password',
    'RU': 'Скрыть пароль',
    'CE': 'Doġanaŋ doş djalaçq̇o'
  },
  'reset.done': {
    'FR': 'Mot de passe modifié.',
    'EN': 'Password changed.',
    'RU': 'Пароль изменён.',
    'CE': 'Doġanaŋ doş xiycina.'
  },
  // ── Proposer un mot (dictionnaire) ───────────────────────────────────────
  // CE : rédigé en cyrillique, latin Dico3, validé par l'auteur le 2026-11-22.
  'dict.propose': {
    'FR': 'Proposer ce mot',
    'EN': 'Suggest this word',
    'RU': 'Предложить это слово',
    'CE': 'Hara doş djadaxiyta'
  },
  'submit.title': {
    'FR': 'Proposer un mot',
    'EN': 'Suggest a word',
    'RU': 'Предложить слово',
    'CE': 'Doş djadaxiyta'
  },
  'submit.intro': {
    'FR': 'Tu connais un mot qui manque ? Propose-le : il sera relu par un '
        'locuteur natif avant d\'être ajouté.',
    'EN': 'Know a word that is missing? Suggest it: a native speaker will '
        'review it before it is added.',
    'RU': 'Знаете слово, которого здесь нет? Предложите его: носитель языка '
        'проверит его перед добавлением.',
    'CE': 'Quzaẋ docu doş xäa ẋuna? Djadaxiyta: ṫetöxnaçul ẋalxa iza '
        'noxçiyŋ mott xuuço tollur du.'
  },
  'submit.cyrillic': {
    'FR': 'En cyrillique',
    'EN': 'In Cyrillic',
    'RU': 'Кириллицей',
    'CE': 'Kirilliceẋ'
  },
  'submit.latin': {
    'FR': 'En latin',
    'EN': 'In Latin script',
    'RU': 'Латиницей',
    'CE': 'Latiniceẋ'
  },
  'submit.meaning': {
    'FR': 'Sens, en français',
    'EN': 'Meaning, in English',
    'RU': 'Значение, по-русски',
    'CE': 'Mäjna'
  },
  'submit.note': {
    'FR': 'Remarque (facultatif)',
    'EN': 'Note (optional)',
    'RU': 'Примечание (необязательно)',
    'CE': 'Bilgaldakqar (ca öşuş)'
  },
  'submit.send': {
    'FR': 'Envoyer',
    'EN': 'Send',
    'RU': 'Отправить',
    'CE': 'Djadaxiyta'
  },
  'submit.thanks': {
    'FR': 'Merci ! Ton mot sera relu avant d\'être ajouté.',
    'EN': 'Thank you! Your word will be reviewed before it is added.',
    'RU': 'Спасибо! Ваше слово проверят перед добавлением.',
    'CE': 'Barkalla! Ṫetöxnaçul ẋalxa ẋaŋ doş tollur du.'
  },
  'submit.err_form': {
    'FR': 'Indique le mot (en cyrillique ou en latin) et son sens.',
    'EN': 'Enter the word (in Cyrillic or Latin) and its meaning.',
    'RU': 'Укажите слово (кириллицей или латиницей) и его значение.',
    'CE': 'Doş (kirilliceẋ ya latiniceẋ) a, cünaŋ mäjna a yazde.'
  },
  'submit.err_cyrillic': {
    'FR': 'Le champ cyrillique doit être écrit en lettres cyrilliques.',
    'EN': 'The Cyrillic field must use Cyrillic letters.',
    'RU': 'Поле «кириллицей» должно быть написано кириллицей.',
    'CE': 'Kirillicaŋ mettig kirillicaŋ elpaşca yazde.'
  },
  'submit.err_latin': {
    'FR': 'Le champ latin doit être écrit en lettres latines.',
    'EN': 'The Latin field must use Latin letters.',
    'RU': 'Поле «латиницей» должно быть написано латиницей.',
    'CE': 'Latinaŋ mettig latinaŋ elpaşca yazde.'
  },

  // ── Barre de lettres tchétchènes (libellés lus par les lecteurs d'écran) ─
  // CE : rédigé en cyrillique, latin Dico3, validé par l'auteur le 2026-11-21.
  'letters.insert': {
    'FR': 'Insérer « {l} »',
    'EN': 'Insert “{l}”',
    'RU': 'Вставить «{l}»',
    'CE': '«{l}» çudilla'
  },
  'letters.shift': {
    'FR': 'Majuscule',
    'EN': 'Capital letter',
    'RU': 'Заглавная буква',
    'CE': 'Dokqa elp'
  },

  // ── Studio (prononciations natives, LinguaCE Voice) ─────────────────────
  // CE : rédigé en cyrillique, latin Dico3, validé par l'auteur le 2026-11-21
  // (« Sacaye », corrigé par l'auteur).
  'studio.title':
      {'FR': 'Studio', 'EN': 'Studio', 'RU': 'Студия', 'CE': 'Studio'},
  'studio.progress': {
    'FR': '{n} / {t} mots enregistrés',
    'EN': '{n} / {t} words recorded',
    'RU': 'Записано слов: {n} / {t}',
    'CE': '{n} / {t} doş djayazdina'
  },
  'studio.record': {
    'FR': 'Enregistrer',
    'EN': 'Record',
    'RU': 'Записать',
    'CE': 'Djayazde'
  },
  'studio.stop':
      {'FR': 'Arrêter', 'EN': 'Stop', 'RU': 'Остановить', 'CE': 'Sacaye'},
  'studio.listen':
      {'FR': 'Écouter', 'EN': 'Listen', 'RU': 'Прослушать', 'CE': 'Ladoġa'},
  'studio.redo': {
    'FR': 'Refaire',
    'EN': 'Redo',
    'RU': 'Перезаписать',
    'CE': 'Yuxa djayazde'
  },
  'studio.keep':
      {'FR': 'Garder', 'EN': 'Keep', 'RU': 'Сохранить', 'CE': 'Ç̇aġde'},
  'studio.skip':
      {'FR': 'Passer', 'EN': 'Skip', 'RU': 'Пропустить', 'CE': 'Ṫexdala'},
  'studio.current': {
    'FR': 'Prise actuelle',
    'EN': 'Current take',
    'RU': 'Текущая запись',
    'CE': 'Hincalera yazdar'
  },
  'studio.hint': {
    'FR': 'Dis le mot une fois, clairement, sans bruit autour.',
    'EN': 'Say the word once, clearly, with no background noise.',
    'RU': 'Произнеси слово один раз, чётко, без шума вокруг.',
    'CE': 'Doş cq̇a ala, q̇ästtina, gonax ġovġa yocuş.'
  },
  'studio.keys': {
    'FR': 'Espace : enregistrer / arrêter · Entrée : garder · → : passer',
    'EN': 'Space: record / stop · Enter: keep · →: skip',
    'RU': 'Пробел: записать / остановить · Enter: сохранить · →: пропустить',
    'CE': 'Space: djayazde / sacaye · Enter: ç̇aġde · →: ṫexdala'
  },
  'studio.mic_denied': {
    'FR': 'Micro refusé. Autorise-le dans les réglages du navigateur ou du '
        'téléphone.',
    'EN': 'Microphone blocked. Allow it in your browser or phone settings.',
    'RU': 'Микрофон заблокирован. Разреши его в настройках браузера или '
        'телефона.',
    'CE': 'Mikrofon djaq̇ovlina bu. Brauzeraŋ ya telefonaŋ parametraşkaẋ '
        'baq̇o lo.'
  },
  'studio.silence': {
    'FR': 'Aucun son détecté. Rapproche-toi du micro.',
    'EN': 'No sound detected. Move closer to the microphone.',
    'RU': 'Звук не обнаружен. Подойди ближе к микрофону.',
    'CE': 'Az ca xeza. Mikrofone gerga ẋaƶa.'
  },
  'studio.saved': {
    'FR': 'Enregistré.',
    'EN': 'Saved.',
    'RU': 'Сохранено.',
    'CE': 'Djayazdina.'
  },
  'studio.done_label': {
    'FR': 'Enregistré',
    'EN': 'Recorded',
    'RU': 'Записано',
    'CE': 'Djayazdina'
  },
  'studio.all_done': {
    'FR': 'Tous les mots sont enregistrés.',
    'EN': 'Every word is recorded.',
    'RU': 'Все слова записаны.',
    'CE': 'Masso a deşnaş djayazdina.'
  },
  'studio.filter_missing': {
    'FR': 'À enregistrer',
    'EN': 'To record',
    'RU': 'Записать',
    'CE': 'Djayazda deza'
  },
  'studio.filter_all':
      {'FR': 'Tous', 'EN': 'All', 'RU': 'Все', 'CE': 'Masso a'},
  'audio.play': {
    'FR': 'Écouter la prononciation',
    'EN': 'Listen to the pronunciation',
    'RU': 'Прослушать произношение',
    'CE': 'Ladoġa'
  },
  'chat.send':
      {'FR': 'Envoyer', 'EN': 'Send', 'RU': 'Отправить', 'CE': 'Djadaxiyta'},
  'chat.language': {'FR': 'Langue :', 'EN': 'Language:', 'RU': 'Язык:', 'CE': 'Mott:'},
  'chat.ai_label': {
    'FR': 'IA Tchétchène',
    'EN': 'Chechen AI',
    'RU': 'Чеченский ИИ',
    'CE': 'Noxçiyŋ AI'
  },
  'chat.welcome': {
    'FR':
        'Marşalla du! Je suis Naxçi, ton assistant IA pour apprendre le tchétchène. Comment puis-je t\'aider aujourd\'hui ?',
    'EN':
        'Marşalla du! I\'m Naxçi, your AI assistant for learning Chechen. How can I help you today?',
    'RU':
        'Marşalla du! Я Naxçi, твой ИИ-помощник для изучения чеченского. Чем могу помочь сегодня?',
    'CE':
        'Marşalla du! So Naxçi ċe yoluş, noxçiyŋ mott jamo ẋuna ġo diyrig qöllina ẋeq̇al (AI) du. Taxana muxa ġo daŋ deza ẋuna?'
  },
  'chat.clear_q': {
    'FR': 'Effacer la conversation ?',
    'EN': 'Clear the conversation?',
    'RU': 'Очистить переписку?',
    'CE': 'Q̇amel djadakqa?'
  },
  'chat.clear_desc': {
    'FR': 'L\'historique sera supprimé définitivement.',
    'EN': 'The history will be permanently deleted.',
    'RU': 'История будет удалена навсегда.',
    'CE': 'Istori djadakqa yur yu.'
  },
  'chat.hint': {
    'FR': 'Écrivez votre message...',
    'EN': 'Type your message...',
    'RU': 'Напишите сообщение...',
    'CE': 'Ẋaŋ xaam yazde...'
  },
  'chat.copy': {
    'FR': 'Copier le texte',
    'EN': 'Copy text',
    'RU': 'Копировать текст',
    'CE': 'Tekst kopde'
  },
  'chat.edit': {'FR': 'Modifier', 'EN': 'Edit', 'RU': 'Изменить', 'CE': 'Ẋaşdo'},
  'chat.regenerate': {
    'FR': 'Régénérer la réponse',
    'EN': 'Regenerate response',
    'RU': 'Сгенерировать заново',
    'CE': 'Yuxa qolla'
  },
  // Suggestions de démarrage (CE : repli sur FR en attendant relecture native)
  'chat.sugg_hello': {
    'FR': 'Comment dit-on bonjour ?',
    'EN': 'How do you say hello?',
    'RU': 'Как сказать «здравствуйте»?',
    'CE': 'Noxçiyŋ mattaẋ marşalla muxa xottu?',
  },
  'chat.sugg_intro': {
    'FR': 'Apprends-moi à me présenter',
    'EN': 'Teach me to introduce myself',
    'RU': 'Научи меня представляться',
    'CE': 'Saynẋoq̇eẋ diyca jamade',
  },
  'chat.sugg_proverb': {
    'FR': 'Donne-moi un proverbe tchétchène',
    'EN': 'Tell me a Chechen proverb',
    'RU': 'Расскажи чеченскую пословицу',
    'CE': 'Noxçiyŋ kica lo suna',
  },
  'chat.copied': {
    'FR': 'Texte copié',
    'EN': 'Text copied',
    'RU': 'Текст скопирован',
    'CE': 'Tekst kopdina'
  },

  // ── Erreurs / validations communes ────────────────────────────────────────
  'err.fill_fields': {
    'FR': 'Veuillez remplir tous les champs.',
    'EN': 'Please fill in all fields.',
    'RU': 'Заполните все поля.',
    'CE': 'Massa mettigaş djayazde.'
  },
  'err.generic': {
    'FR': 'Une erreur est survenue. Réessaie.',
    'EN': 'Something went wrong. Try again.',
    'RU': 'Произошла ошибка. Попробуйте снова.',
    'CE': 'ġalat xilla. Yuxa ġort.'
  },
  'err.session_expired': {
    'FR': 'Session expirée. Reconnecte-toi.',
    'EN': 'Session expired. Please sign in again.',
    'RU': 'Сессия истекла. Войдите снова.',
    'CE': 'Sessiyŋ xan çeqyalla.'
  },
  'err.quota_reached': {
    'FR': 'Limite quotidienne du chat atteinte. Réessaie demain.',
    'EN': 'Daily chat limit reached. Try again tomorrow.',
    'RU': 'Дневной лимит чата исчерпан. Попробуйте завтра.',
    'CE': 'Dinaŋ norma qoç-na.'
  },

  'err.google_signin': {
    'FR': 'Connexion Google échouée.',
    'EN': 'Google sign-in failed.',
    'RU': 'Не удалось войти через Google.',
    'CE': 'ġalat xilla. Yuxa ġort.'
  },

  // ── Inscription (register_screen.dart) ──────────────────────────────────
  'reg.err_password_short': {
    'FR': 'Le mot de passe doit contenir au moins 6 caractères.',
    'EN': 'Password must be at least 6 characters.',
    'RU': 'Пароль должен содержать не менее 6 символов.',
    // CE : reprend err.generic verbatim (sûr) plutôt que de composer une
    // phrase inédite non relue par un locuteur natif.
    'CE': 'ġalat xilla. Yuxa ġort.'
  },
  'reg.err_password_mismatch': {
    'FR': 'Les mots de passe ne correspondent pas.',
    'EN': 'Passwords don\'t match.',
    'RU': 'Пароли не совпадают.',
    'CE': 'ġalat xilla. Yuxa ġort.'
  },
  // CE non fourni volontairement (repli sur le FR, cf. tr()) : c'est un
  // message de succès, pas une erreur — pas de phrase CE sûre existante à
  // réutiliser ici (contrairement aux deux clés d'erreur ci-dessus).
  'reg.check_email': {
    'FR': 'Vérifie ton email pour confirmer ton compte.',
    'EN': 'Check your email to confirm your account.',
    'RU': 'Проверьте почту, чтобы подтвердить аккаунт.',
    'CE': 'Ẋaŋ djayazdar ṫeç̇aġəyarẋama ẋayŋ poşta ẋaƶa.',
  },

  // ── Exercices ─────────────────────────────────────────────────────────────
  'ex.tap_flip': {
    'FR': 'Tapez la carte pour la retourner',
    'EN': 'Tap the card to flip it',
    'RU': 'Нажмите на карточку, чтобы перевернуть',
    'CE': 'Kart yuxaerzo ṫetajae'
  },
  'ex.tap_translate': {
    'FR': 'Tapez pour voir la traduction',
    'EN': 'Tap to see the translation',
    'RU': 'Нажмите, чтобы увидеть перевод',
    'CE': 'Goçe gayta ṫetajae'
  },
  'ex.understood': {
    'FR': 'J\'ai compris → +5 XP',
    'EN': 'Got it → +5 XP',
    'RU': 'Понятно → +5 XP',
    'CE': 'Qiytira → +5 XP'
  },
  'ex.next': {'FR': 'Suivant →', 'EN': 'Next →', 'RU': 'Дальше →', 'CE': 'Djaxo →'},
  'ex.finish': {
    'FR': 'Terminer la leçon 🎓',
    'EN': 'Finish the lesson 🎓',
    'RU': 'Завершить урок 🎓',
    'CE': 'Deşar çeqdakqa 🎓'
  },
  'ex.hint': {
    'FR': '💡 Indice : {x}',
    'EN': '💡 Hint: {x}',
    'RU': '💡 Подсказка: {x}',
    'CE': '💡 ġo: {x}'
  },
  'ex.answer_hint': {
    'FR': 'Ta réponse en latin…',
    'EN': 'Your answer in Latin…',
    'RU': 'Ваш ответ латиницей…',
    'CE': 'Ẋaŋ ƶop latiniyca…'
  },
  'ex.check': {'FR': 'Vérifier', 'EN': 'Check', 'RU': 'Проверить', 'CE': 'Talla'},
  'ex.perfect': {
    'FR': '🎉 Parfait !',
    'EN': '🎉 Perfect!',
    'RU': '🎉 Отлично!',
    'CE': '🎉 Dika!'
  },
  'ex.correct_answer': {
    'FR': '💡 La bonne réponse :',
    'EN': '💡 The correct answer:',
    'RU': '💡 Правильный ответ:',
    'CE': '💡 Niysa ƶop:'
  },
  'ex.correct':
      {'FR': 'Correct !', 'EN': 'Correct!', 'RU': 'Верно!', 'CE': 'Niysa!'},
  'ex.not_quite': {
    'FR': 'Pas tout à fait…',
    'EN': 'Not quite…',
    'RU': 'Не совсем…',
    'CE': 'Dac iştta…'
  },
  'ex.answer_is': {
    'FR': 'Réponse : {x}',
    'EN': 'Answer: {x}',
    'RU': 'Ответ: {x}',
    'CE': 'Ƶop: {x}'
  },
  'ex.done_perfect':
      {'FR': 'Parfait !', 'EN': 'Perfect!', 'RU': 'Отлично!', 'CE': 'Dika!'},
  'ex.done': {
    'FR': 'Leçon terminée !',
    'EN': 'Lesson complete!',
    'RU': 'Урок завершён!',
    'CE': 'Deşar çeqdälla!'
  },
  'ex.xp_earned':
      {'FR': 'XP gagnés', 'EN': 'XP earned', 'RU': 'Получено XP', 'CE': 'Däkqina XP'},
  'ex.mistakes':
      {'FR': 'Erreurs', 'EN': 'Mistakes', 'RU': 'Ошибки', 'CE': 'ġalataş'},
  'ex.exercises':
      {'FR': 'Exercices', 'EN': 'Exercises', 'RU': 'Упражнения', 'CE': 'Bolxaş'},
  'ex.quit_q': {
    'FR': 'Quitter la leçon ?',
    'EN': 'Leave the lesson?',
    'RU': 'Выйти из урока?',
    'CE': 'Deşar dita?'
  },
  'ex.quit_desc': {
    'FR':
        'Ta progression est sauvegardée — tu reprendras où tu t\'es arrêté. L\'XP sera accordé à la fin de la leçon.',
    'EN':
        'Your progress is saved — you\'ll pick up where you left off. XP is awarded when you finish the lesson.',
    'RU':
        'Прогресс сохранён — вы продолжите с того же места. XP начисляется после завершения урока.',
    'CE': 'Ẋaŋ progress ç̇aġdina du.'
  },
  'ex.quit_leave': {
    'FR': 'Quitter',
    'EN': 'Leave',
    'RU': 'Выйти',
    'CE': 'Aravala'
  },
  // CE composé de tournures déjà présentes dans ce fichier
  // (« Hinca … yac/bac » pour « pas encore de … », « Sixxa xir du »).
  'ex.empty_title': {
    'FR': 'Leçon en préparation',
    'EN': 'Lesson in the works',
    'RU': 'Урок в подготовке',
    'CE': 'Hinca bolx bac'
  },
  'ex.empty_desc': {
    'FR': 'Cette leçon n\'a pas encore d\'exercices. Reviens bientôt !',
    'EN': 'This lesson has no exercises yet. Check back soon!',
    'RU': 'В этом уроке пока нет упражнений. Загляните позже!',
    'CE': 'Hinca bolx bac. Sixxa xir du!'
  },
  'ex.save_failed': {
    'FR': 'Hors ligne — ta progression n\'a pas pu être enregistrée.',
    'EN': 'Offline — your progress couldn\'t be saved.',
    'RU': 'Нет сети — прогресс не удалось сохранить.',
    'CE': 'Internet yac — progress ç̇aġdina dac.'
  },

  // ── Mot de passe oublié ───────────────────────────────────────────────────
  'forgot.title': {
    'FR': 'Mot de passe oublié ?',
    'EN': 'Forgot password?',
    'RU': 'Забыли пароль?',
    'CE': 'Doġanaŋ doş dicdella?'
  },
  'forgot.desc': {
    'FR':
        'Saisis ton adresse email et nous t\'enverrons un lien pour réinitialiser ton mot de passe.',
    'EN':
        'Enter your email and we\'ll send you a link to reset your password.',
    'RU':
        'Введите email — мы отправим ссылку для сброса пароля.',
    'CE':
        'Ẋaŋ elektronni poşt yazde, doş yuxametta link djaẋür du oxa ẋuna.'
  },
  'forgot.email': {
    'FR': 'Adresse email',
    'EN': 'Email address',
    'RU': 'Электронная почта',
    'CE': 'Elektronni poşt'
  },
  'forgot.send': {
    'FR': 'Envoyer le lien',
    'EN': 'Send the link',
    'RU': 'Отправить ссылку',
    'CE': 'Link djaẋa'
  },
  'forgot.back': {
    'FR': 'Retour à la connexion',
    'EN': 'Back to sign in',
    'RU': 'Назад ко входу',
    'CE': 'Çuvaxare yuxa'
  },
  'forgot.sent_title': {
    'FR': 'Email envoyé !',
    'EN': 'Email sent!',
    'RU': 'Письмо отправлено!',
    'CE': 'Email djaẋna!'
  },
  'forgot.sent_to': {
    'FR': 'Un lien de réinitialisation a été envoyé à :',
    'EN': 'A reset link has been sent to:',
    'RU': 'Ссылка для сброса отправлена на:',
    'CE': 'Yuxametta link djaẋna:'
  },
  'forgot.check_inbox': {
    'FR':
        'Vérifie ta boîte de réception (et tes spams) puis clique sur le lien pour choisir un nouveau mot de passe.',
    'EN':
        'Check your inbox (and spam) then click the link to choose a new password.',
    'RU':
        'Проверьте почту (и спам), затем нажмите на ссылку, чтобы задать новый пароль.',
    'CE':
        'Ẋaŋ poşt talla (spam a), ṫakqa link ṫetajae kerla doş ẋarƶa.'
  },
  'forgot.other_email': {
    'FR': 'Utiliser une autre adresse',
    'EN': 'Use another address',
    'RU': 'Использовать другой адрес',
    'CE': 'Qin adres lela'
  },
  'forgot.err_empty': {
    'FR': 'Veuillez entrer votre adresse email.',
    'EN': 'Please enter your email address.',
    'RU': 'Введите ваш email.',
    'CE': 'Ẋaŋ elektronni poşt yazde.'
  },
  'forgot.err_invalid': {
    'FR': 'Adresse email invalide.',
    'EN': 'Invalid email address.',
    'RU': 'Неверный email.',
    'CE': 'Elektronni poşt niysa yac.'
  },
};
