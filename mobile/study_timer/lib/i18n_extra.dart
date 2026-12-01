import 'i18n_data.dart';

// Traductions supplementaires. Chaque entree: [francais, english, arabe].
// La recherche ignore les accents et la casse, et reconnait aussi le texte anglais.
const List<List<String>> kExtra = [
  ["FAITES-LE\nARRIVER.", "MAKE IT\nHAPPEN.", "\u0627\u062C\u0639\u0644\u0647\u0627 \u062A\u062A\u062D\u0642\u0642."],
  ["FAITES-LE", "MAKE IT", "\u0627\u062C\u0639\u0644\u0647\u0627"],
  ["ARRIVER.", "HAPPEN.", "\u062A\u062A\u062D\u0642\u0642."],
  ["OU", "OR", "\u0623\u0648"],
  ["Focus", "Focus", "\u062A\u0631\u0643\u064A\u0632"],
  ["Progrès", "Progress", "\u0627\u0644\u062A\u0642\u062F\u0645"],
  ["Réussite", "Achieve", "\u0627\u0644\u0625\u0646\u062C\u0627\u0632"],
  // ---- Connexion / inscription
  ["STUDY TIMER", "STUDY TIMER", "STUDY TIMER"],
  ["VOTRE TEMPS. VOS OBJECTIFS. VOTRE RÉUSSITE.", "YOUR TIME. YOUR GOALS. YOUR SUCCESS.", "وقتك. أهدافك. نجاحك."],
  ["CONÇU POUR VOTRE MEILLEURE VERSION ✦", "MADE FOR YOUR BEST SELF ✦", "صُمّم لأفضل نسخة منك ✦"],
  ["STUDY APP • MODE CONCENTRATION", "STUDY APP • FOCUS MODE", "STUDY APP • وضع التركيز"],
  ["STUDY APP • TON ESPACE PERSONNEL", "STUDY APP • YOUR PERSONAL SPACE", "STUDY APP • مساحتك الشخصية"],
  ["Bon retour !", "Welcome back!", "مرحباً بعودتك!"],
  ["Votre prochaine séance productive commence ici.", "Your next productive session starts here.", "تبدأ جلستك المنتجة القادمة هنا."],
  ["Adresse e-mail", "Email address", "البريد الإلكتروني"],
  ["Entrez un e-mail valide", "Enter a valid email", "أدخل بريداً إلكترونياً صالحاً"],
  ["Entrez votre mot de passe", "Enter your password", "أدخل كلمة المرور"],
  ["Entrez votre prénom", "Enter your first name", "أدخل اسمك"],
  ["Entrez votre nom", "Enter your last name", "أدخل لقبك"],
  ["Prénom", "First name", "الاسم"],
  ["Nom", "Last name", "اللقب"],
  ["Choisissez un pseudonyme", "Choose a username", "اختر اسم مستخدم"],
  ["Votre pays (facultatif)", "Your country (optional)", "بلدك (اختياري)"],
  ["6 caractères minimum", "Minimum 6 characters", "6 أحرف على الأقل"],
  ["SE CONNECTER", "SIGN IN", "تسجيل الدخول"],
  ["CRÉER UN COMPTE", "CREATE ACCOUNT", "إنشاء حساب"],
  ["S'inscrire", "Sign Up", "إنشاء حساب"],
  ["Créez votre compte", "Create your account", "أنشئ حسابك"],
  ["Vous n'avez pas de compte ?", "Don't have an account?", "ليس لديك حساب؟"],
  ["Vous avez déjà un compte ?", "Already have an account?", "لديك حساب بالفعل؟"],
  ["Commencez votre parcours de productivité dès aujourd'hui.", "Start your productivity journey today.", "ابدأ رحلة إنتاجيتك اليوم."],
  ["Restez concentré. Atteignez vos objectifs.", "Stay focused. Reach your goals.", "ابقَ مركّزاً. حقّق أهدافك."],
  ["De petits pas chaque jour mènent à de grands résultats.", "Small steps every day lead to big results.", "خطوات صغيرة كل يوم تقود إلى نتائج كبيرة."],
  ["RESTEZ CONCENTRÉ", "STAY FOCUSED", "ابقَ مركّزاً"],
  ["CONTINUEZ. CHAQUE MINUTE COMPTE.", "KEEP GOING. EVERY MINUTE COUNTS.", "واصل. كل دقيقة تُحتسب."],
  ["Mot de passe", "Password", "كلمة المرور"],
  ["Email", "Email", "البريد الإلكتروني"],
  ["Pseudonyme", "Username", "اسم المستخدم"],
  ["Pays", "Country", "البلد"],
  ["Une erreur est survenue", "An error occurred", "حدث خطأ"],
  ["Ce champ est obligatoire", "This field is required", "هذا الحقل إلزامي"],

  // ---- Accueil
  ["Accès rapide", "Quick access", "وصول سريع"],
  ["Tout ce dont vous avez besoin au même endroit.", "Everything you need in one place.", "كل ما تحتاجه في مكان واحد."],
  ["Chaque minute investie aujourd'hui vous rapproche de vos objectifs.", "Every minute you invest today brings you closer to your goals.", "كل دقيقة تستثمرها اليوم تقربك من أهدافك."],
  ["Commencer à étudier", "Start focusing", "ابدأ التركيز"],
  ["PRÊT À VOUS CONCENTRER", "READY TO FOCUS", "جاهز للتركيز"],
  ["Votre progression", "Your progress", "تقدمك"],
  ["Progressez, une séance à la fois.", "Keep growing, one session at a time.", "استمر في النمو، جلسة بعد جلسة."],
  ["XP total", "Total XP", "إجمالي نقاط الخبرة"],
  ["Niveau actuel", "Current level", "المستوى الحالي"],
  ["VOTRE NIVEAU", "YOUR LEVEL", "مستواك"],
  ["Progression du niveau", "Level progress", "تقدم المستوى"],
  ["Classement", "Leaderboard", "الترتيب"],
  ["Comparez votre classement avec les autres", "Compare your ranking with others", "قارن ترتيبك مع الآخرين"],
  ["Amis", "Friends", "الأصدقاء"],
  ["Connectez-vous et étudiez ensemble", "Connect and study together", "تواصل وادرس مع الآخرين"],
  ["Étudiez avec les autres et discutez en direct", "Study with others and chat live", "ادرس مع الآخرين وتحدّث مباشرة"],
  ["Planificateur", "Study Planner", "المخطِّط"],
  ["Organisez vos tâches et votre calendrier", "Organize your tasks and calendar", "نظّم مهامك وتقويمك"],
  ["Sons et ambiances", "Sounds & Ambience", "أصوات وأجواء"],
  ["Pluie, forêt, bruit blanc et plus", "Rain, forest, white noise and more", "مطر، غابة، ضجيج أبيض وأكثر"],
  ["Mon profil", "My Profile", "ملفي الشخصي"],
  ["Gérez vos informations personnelles", "Manage your personal information", "أدِر معلوماتك الشخصية"],
  ["Restez régulier. Votre futur vous remerciera !", "Stay consistent. Your future self will thank you!", "حافظ على الاستمرارية. سيشكرك مستقبلك!"],
  ["Séances récentes", "Recent Sessions", "الجلسات الأخيرة"],
  ["Toutes vos séances", "All your sessions", "جميع جلساتك"],
  ["Voir details", "View details", "عرض التفاصيل"],
  ["Prêt pour un défi ?", "Ready for a challenge?", "هل أنت مستعد لتحدٍّ؟"],
  ["Continuez comme ça !", "Keep it going!", "واصل هكذا!"],

  // ---- Statistiques
  ["Vos statistiques", "Your Statistics", "إحصاءاتك"],
  ["Suivez vos progrès et améliorez-vous.", "Track your progress and improve.", "تابع تقدمك وتحسّن."],
  ["Étude du jour", "Today's Study", "دراسة اليوم"],
  ["Temps total", "Total Time", "الوقت الإجمالي"],
  ["Séances d'étude", "Study sessions", "جلسات الدراسة"],
  ["Série d'étude", "Study Streak", "سلسلة الدراسة"],
  ["Par séance", "Per session", "لكل جلسة"],
  ["Activité hebdomadaire", "Weekly activity", "النشاط الأسبوعي"],
  ["Temps d'étude total cette semaine", "Total study time this week", "إجمالي وقت الدراسة هذا الأسبوع"],
  ["Vos dernières activités d'étude", "Your latest study activities", "آخر أنشطتك الدراسية"],
  ["Votre temps d'étude ces 7 derniers jours", "Your study time over the last 7 days", "وقت دراستك خلال آخر 7 أيام"],
  ["7 derniers jours", "Last 7 Days", "آخر 7 أيام"],
  ["Répartition des études", "Study Distribution", "توزيع الدراسة"],
  ["Temps passé par matière", "Time spent on each subject", "الوقت المستغرق في كل مادة"],
  ["Progression quotidienne", "Daily progress", "التقدم اليومي"],
  ["Aucune activité pour le moment.", "No activity yet.", "لا يوجد نشاط بعد."],
  ["Aucune séance validée pour le moment.", "No validated sessions yet.", "لا توجد جلسات معتمدة بعد."],
  ["Non comptée", "Not counted", "غير محتسبة"],
  ["Étudiées", "Studied", "المدروسة"],
  ["Temps étudié", "Time studied", "الوقت المدروس"],

  // ---- Timer
  ["VOTRE MATIÈRE", "YOUR SUBJECT", "مادتك"],
  ["DURÉE DE LA SÉANCE", "SESSION DURATION", "مدة الجلسة"],
  ["CHOISISSEZ VOTRE MODE", "CHOOSE YOUR MODE", "اختر نمطك"],
  ["25 min de travail, puis 5 min de pause.", "25 min of work, then a 5 min break.", "25 دقيقة عمل ثم 5 دقائق استراحة."],
  ["Pause bien méritée", "Well-deserved break", "استراحة مستحقة"],
  ["Choisir une matière", "Choose a subject", "اختر مادة"],

  // ---- Challenges
  ["Défie-toi et progresse avec les autres.", "Challenge yourself and progress with others.", "تحدَّ نفسك وتقدّم مع الآخرين."],
  ["Défie-toi, dépasse tes limites et progresse avec tes amis.", "Challenge yourself, push your limits and progress with your friends.", "تحدَّ نفسك وتجاوز حدودك وتقدّم مع أصدقائك."],
  ["Explorer les challenges", "Explore challenges", "استكشف التحديات"],
  ["Créer un défi", "Create a challenge", "إنشاء تحدٍّ"],
  ["Aucun challenge pour le moment", "No challenges yet", "لا توجد تحديات حالياً"],
  ["Crée-en un ou rejoins-en un avec un code.", "Create one or join with a code.", "أنشئ تحدياً أو انضم برمز."],
  ["Lance ton défi !", "Launch your challenge!", "أطلق تحديك!"],
  ["Invite tes amis à participer !", "Invite your friends to join!", "ادعُ أصدقاءك للمشاركة!"],
  ["Fixe un objectif et invite tes amis.", "Set a goal and invite your friends.", "حدّد هدفاً وادعُ أصدقاءك."],
  ["Choisis ton mode de défi", "Choose your challenge mode", "اختر نمط التحدي"],
  ["Choisis un titre motivant", "Pick a motivating title", "اختر عنواناً محفزاً"],
  ["Définis le nombre de minutes", "Set the number of minutes", "حدّد عدد الدقائق"],
  ["Combien de jours va durer le challenge ?", "How many days will the challenge last?", "كم يوماً سيستمر التحدي؟"],
  ["Nom du challenge", "Challenge name", "اسم التحدي"],
  ["Type de challenge", "Challenge type", "نوع التحدي"],
  ["Ex : Défi semaine d'étude", "Ex: Study Week Challenge", "مثال: تحدي أسبوع الدراسة"],
  ["Le premier à atteindre l'objectif gagne.", "The first to reach the goal wins.", "أول من يبلغ الهدف يفوز."],
  ["Classement par temps d'étude", "Ranking by study time", "الترتيب حسب وقت الدراسة"],
  ["Classement selon le temps d'étude total.", "Ranking by total study time.", "الترتيب حسب إجمالي وقت الدراسة."],
  ["Atteins un objectif de minutes pendant la période.", "Reach a minutes goal during the period.", "حقّق هدفاً من الدقائق خلال الفترة."],
  ["Étudie au moins X minutes chaque jour.", "Study at least X minutes every day.", "ادرس X دقيقة على الأقل كل يوم."],
  ["Code :", "Code:", "الرمز:"],
  ["Code copié", "Code copied", "تم نسخ الرمز"],
  ["Rejoindre une salle", "Join a room", "الانضمام إلى غرفة"],

  // ---- Classements
  ["LE CLASSEMENT", "THE LEADERBOARD", "الترتيب"],
  ["TON CLASSEMENT", "YOUR RANKING", "ترتيبك"],
  ["CHAMPIONS DE L'ÉTUDE", "STUDY CHAMPIONS", "أبطال الدراسة"],
  ["MEILLEURS PROFILS", "TOP PERFORMERS", "أفضل المؤدين"],
  ["Découvre les meilleurs et dépasse tes limites.", "Discover the best and push your limits.", "اكتشف الأفضل وتجاوز حدودك."],
  ["Les meilleurs participants", "Top participants", "أفضل المشاركين"],
  ["Le classement est vide", "The leaderboard is empty", "الترتيب فارغ"],
  ["Impossible de charger le classement", "Unable to load the leaderboard", "تعذّر تحميل الترتيب"],
  ["Sois le premier à apparaître ici ! 🚀", "Be the first to appear here! 🚀", "كن أول من يظهر هنا! 🚀"],
  ["Pas encore classé", "Not ranked yet", "غير مصنّف بعد"],
  ["Pas encore de classement", "No ranking yet", "لا يوجد ترتيب بعد"],
  ["Cette semaine", "This week", "هذا الأسبوع"],
  ["Ce mois", "This month", "هذا الشهر"],
  ["Tout le temps", "All time", "طوال الوقت"],
  ["Classement général", "Overall leaderboard", "الترتيب العام"],
  ["Général", "Overall", "عام"],
  ["Semaine", "Week", "أسبوع"],
  ["Mois", "Month", "شهر"],
  ["Étudiant", "Student", "طالب"],
  ["EXPÉRIENCE", "EXPERIENCE", "الخبرة"],

  // ---- Badges
  ["Collection de badges", "Badge collection", "مجموعة الشارات"],
  ["Actualiser les badges", "Refresh badges", "تحديث الشارات"],
  ["Aucun badge disponible", "No badges available", "لا توجد شارات متاحة"],
  ["À débloquer", "To unlock", "للفتح"],
  ["Chaque effort mérite une récompense.", "Every effort deserves a reward.", "كل جهد يستحق مكافأة."],
  ["Continue à étudier pour débloquer les récompenses.", "Keep studying to unlock rewards.", "واصل الدراسة لفتح المكافآت."],
  ["Reviens après ta prochaine session !", "Come back after your next session!", "عد بعد جلستك القادمة!"],
  ["Chaque petite étape vous rapproche de la réussite.", "Every small step brings you closer to success.", "كل خطوة صغيرة تقربك من النجاح."],

  // ---- Amis
  ["Mes amis", "My friends", "أصدقائي"],
  ["Trouver des amis", "Find friends", "ابحث عن أصدقاء"],
  ["Votre réseau d'apprentissage", "Your learning network", "شبكتك التعليمية"],
  ["Votre réseau commence ici", "Your network starts here", "تبدأ شبكتك هنا"],
  ["Rejoignez d'autres étudiants et progressez ensemble.", "Join other students and progress together.", "انضم إلى طلاب آخرين وتقدّموا معاً."],
  ["Rechercher un pseudonyme...", "Search for a username...", "ابحث عن اسم مستخدم..."],
  ["Écrivez au moins 2 caractères.", "Type at least 2 characters.", "اكتب حرفين على الأقل."],
  ["Cherchez des utilisateurs et invitez-les à rejoindre votre cercle.", "Search for users and invite them to join your circle.", "ابحث عن مستخدمين وادعُهم للانضمام إلى دائرتك."],
  ["Demandes reçues", "Received requests", "الطلبات المستلمة"],
  ["Demandes envoyées", "Sent requests", "الطلبات المرسلة"],
  ["Aucune demande", "No requests", "لا توجد طلبات"],
  ["Aucune invitation en attente", "No pending invitations", "لا توجد دعوات معلّقة"],
  ["Vos invitations en attente", "Your pending invitations", "دعواتك المعلّقة"],
  ["Les personnes qui souhaitent vous ajouter", "People who want to add you", "أشخاص يريدون إضافتك"],
  ["Les invitations que vous envoyez apparaîtront ici.", "Invitations you send will appear here.", "ستظهر هنا الدعوات التي ترسلها."],
  ["Vous êtes à jour ! Les nouvelles invitations apparaîtront ici.", "You're all caught up! New invitations will appear here.", "لا جديد! ستظهر الدعوات الجديدة هنا."],
  ["En attente de réponse", "Awaiting reply", "بانتظار الرد"],
  ["Supprimer cet ami ?", "Remove this friend?", "حذف هذا الصديق؟"],
  ["Utilisateur introuvable", "User not found", "المستخدم غير موجود"],
  ["Communauté", "Community", "المجتمع"],

  // ---- Planificateur
  ["VOTRE PLAN D'ÉTUDE", "YOUR STUDY PLAN", "خطتك الدراسية"],
  ["Planifiez. Concentrez-vous. Réussissez.", "Plan. Focus. Succeed.", "خطّط. ركّز. انجح."],
  ["Organisez vos objectifs.", "Organize your goals.", "نظّم أهدافك."],
  ["Organisez votre prochaine séance.", "Plan your next session.", "خطّط لجلستك القادمة."],
  ["Tout est sous contrôle !", "Everything is under control!", "كل شيء تحت السيطرة!"],
  ["Un nouvel objectif", "A new goal", "هدف جديد"],
  ["Choisis ton prochain objectif", "Choose your next goal", "اختر هدفك التالي"],
  ["Votre calendrier", "Your calendar", "تقويمك"],
  ["Choisissez une date pour voir vos tâches", "Pick a date to see your tasks", "اختر تاريخاً لعرض مهامك"],
  ["Journée libre", "Free day", "يوم حر"],
  ["Aucune tâche à venir. Ajoutez un nouvel objectif pour continuer.", "No upcoming tasks. Add a new goal to keep going.", "لا توجد مهام قادمة. أضف هدفاً جديداً للمتابعة."],
  ["Aucune tâche programmée pour cette date.", "No tasks scheduled for this date.", "لا توجد مهام مجدولة لهذا التاريخ."],
  ["Les tâches que vous terminez apparaîtront dans cette section.", "Tasks you complete will appear in this section.", "ستظهر المهام التي تنهيها في هذا القسم."],
  ["Tâches terminées", "Completed tasks", "المهام المنتهية"],
  ["Tous vos objectifs accomplis", "All your goals completed", "تم إنجاز جميع أهدافك"],
  ["Titre de la tâche", "Task title", "عنوان المهمة"],
  ["Ex : Réviser le chapitre 3", "e.g. Review chapter 3", "مثال: مراجعة الفصل 3"],
  ["Date et heure", "Date and time", "التاريخ والوقت"],
  ["Durée estimée", "Estimated duration", "المدة المقدّرة"],
  ["Entrez une durée entre 1 et 720 minutes", "Enter a duration between 1 and 720 minutes", "أدخل مدة بين 1 و720 دقيقة"],
  ["Enregistrer la tâche", "Save task", "حفظ المهمة"],
  ["Enregistrement...", "Saving...", "جارٍ الحفظ..."],
  ["Supprimer cette tâche ?", "Delete this task?", "حذف هذه المهمة؟"],
  ["Tâche supprimée", "Task deleted", "تم حذف المهمة"],
  ["À faire", "To do", "للإنجاز"],
  ["À venir", "Upcoming", "قادم"],
  ["Terminée", "Completed", "منتهية"],
  ["Étudier", "Study", "ادرس"],
  ["Exemple : TN", "e.g. TN", "مثال: TN"],

  // ---- Study Rooms
  ["ÉTUDIEZ ENSEMBLE", "STUDY TOGETHER", "ادرسوا معاً"],
  ["Créer une salle", "Create a room", "إنشاء غرفة"],
  ["Crée un espace calme et concentre-toi sur tes objectifs.", "Create a calm space and focus on your goals.", "أنشئ مساحة هادئة وركّز على أهدافك."],
  ["Aucune salle pour le moment", "No rooms yet", "لا توجد غرف حالياً"],
  ["Aucune salle publique", "No public rooms", "لا توجد غرف عامة"],
  ["Les salles publiques disponibles apparaîtront ici.", "Available public rooms will appear here.", "ستظهر هنا الغرف العامة المتاحة."],
  ["Salle privée", "Private room", "غرفة خاصة"],
  ["Code de la salle", "Room code", "رمز الغرفة"],
  ["Copier le code", "Copy code", "نسخ الرمز"],
  ["Propriétaire", "Owner", "المالك"],
  ["Pas encore de messages", "No messages yet", "لا توجد رسائل بعد"],
  ["Lance la conversation avec ton groupe !", "Start the conversation with your group!", "ابدأ المحادثة مع مجموعتك!"],
  ["Écris un message...", "Write a message...", "اكتب رسالة..."],
  ["Tu ne seras plus membre de cette salle.", "You will no longer be a member of this room.", "لن تكون عضواً في هذه الغرفة بعد الآن."],

  // ---- Ambiances
  ["Trouve ton ambiance", "Find your ambience", "اعثر على أجوائك"],
  ["Bibliothèque sonore", "Sound library", "مكتبة الأصوات"],
  ["Programme la fin de ton ambiance.", "Schedule the end of your ambience.", "حدّد موعد انتهاء الأجواء."],

  // ---- Profil / confidentialite
  ["Informations personnelles", "Personal information", "المعلومات الشخصية"],
  ["Gère les informations de ton compte.", "Manage your account information.", "أدِر معلومات حسابك."],
  ["Ton prénom", "Your first name", "اسمك"],
  ["Ton nom", "Your last name", "لقبك"],
  ["Choisis la langue de ton application.", "Choose your app language.", "اختر لغة التطبيق."],
  ["Personnalise le thème de ton espace.", "Customize your space's theme.", "خصّص مظهر مساحتك."],
  ["Tes préférences sont enregistrées automatiquement après chaque modification.", "Your preferences are saved automatically after each change.", "تُحفظ تفضيلاتك تلقائياً بعد كل تعديل."],
  ["Choisis qui peut consulter tes statistiques et ta progression.", "Choose who can see your statistics and progress.", "اختر من يمكنه الاطلاع على إحصاءاتك وتقدمك."],
  ["Visibilité des statistiques", "Statistics visibility", "ظهور الإحصاءات"],
  ["Apparaître dans le classement", "Appear in the leaderboard", "الظهور في الترتيب"],
  ["Décide si ton profil apparaît dans le classement des étudiants.", "Decide whether your profile appears in the student leaderboard.", "قرر ما إذا كان ملفك يظهر في ترتيب الطلاب."],
  ["Ton profil est masqué du classement.", "Your profile is hidden from the leaderboard.", "ملفك مخفي من الترتيب."],
  ["Ton profil est visible dans le classement.", "Your profile is visible in the leaderboard.", "ملفك ظاهر في الترتيب."],
  ["Tu contrôles tes informations", "You control your information", "أنت تتحكم في معلوماتك"],
  ["Tout le monde peut la rejoindre", "Anyone can join", "يمكن للجميع الانضمام"],
  ["Moi seulement", "Only me", "أنا فقط"],
  ["Tout le monde", "Everyone", "الجميع"],
  ["(moi)", "(me)", "(أنا)"],
];

class _P {
  final RegExp re;
  final List<String> t;
  final bool rec;
  _P(String src, this.t, [this.rec = false])
      : re = RegExp(_accentRx(src), caseSensitive: false);
}

// Textes avec nombres ou noms (le motif est ecrit sans accents)
final List<_P> _pats = [
  _P(r'^(\d+) ami\(s\) gardent leurs statistiques privees\.$', [
    "{1} ami(s) gardent leurs statistiques privées.",
    "{1} friend(s) keep their statistics private.",
    "{1} أصدقاء يحتفظون بإحصاءاتهم خاصة."
  ]),
  _P(r'^(\d+) membres?$',
      ["{1} membres", "{1} members", "{1} أعضاء"]),
  _P(r'^(\d+) participant\(s\)$',
      ["{1} participant(s)", "{1} participant(s)", "{1} مشارك(ين)"]),
  _P(r'^(\d+) etudiants$',
      ["{1} étudiants", "{1} students", "{1} طلاب"]),
  _P(r'^(\d+) xp pour le niveau (\d+)$', [
    "{1} XP pour le niveau {2}",
    "{1} XP to level {2}",
    "{1} نقطة خبرة للمستوى {2}"
  ]),
  _P(r'^(\d+) tache\(s\) programmee\(s\)$', [
    "{1} tâche(s) programmée(s)",
    "{1} task(s) scheduled",
    "{1} مهمة(مهام) مجدولة"
  ]),
  _P(r'^(\d+) ami\(s\) dans votre reseau$', [
    "{1} ami(s) dans votre réseau",
    "{1} friend(s) in your network",
    "{1} صديق(أصدقاء) في شبكتك"
  ]),
  _P(r'^(\d+) tache\(s\) necessitent votre attention$', [
    "{1} tâche(s) nécessitent votre attention",
    "{1} task(s) need your attention",
    "{1} مهمة(مهام) تحتاج إلى انتباهك"
  ]),
  _P(r'^(\d+) ambiances$',
      ["{1} ambiances", "{1} ambiences", "{1} أجواء"]),
  _P(r'^(\d+) action\(s\) en attente de synchronisation$', [
    "{1} action(s) en attente de synchronisation",
    "{1} action(s) waiting to sync",
    "{1} إجراء(ات) بانتظار المزامنة"
  ]),
  _P(r'^(\d+) tache\(s\) a realiser$', [
    "{1} tâche(s) à réaliser",
    "{1} task(s) to complete",
    "{1} مهمة(مهام) للإنجاز"
  ]),
  _P(r'^(\d+) tache\(s\)$',
      ["{1} tâche(s)", "{1} task(s)", "{1} مهمة(مهام)"]),
  _P(r'^(\d+) seance\(s\)$',
      ["{1} séance(s)", "{1} session(s)", "{1} جلسة(جلسات)"]),
  _P(r'^(\d+) min etudiees \(\+(\d+) xp\)$', [
    "{1} min étudiées (+{2} XP)",
    "{1} min studied (+{2} XP)",
    "{1} دقيقة دراسة (+{2} نقطة خبرة)"
  ]),
  _P(r'^(\d+) xp to next level$', [
    "{1} XP avant le niveau suivant",
    "{1} XP to next level",
    "{1} نقطة خبرة للمستوى التالي"
  ]),
  _P(r'^(\d+) xp au total$',
      ["{1} XP au total", "{1} XP in total", "{1} نقطة خبرة في المجموع"]),
  _P(r'^(\d+)/(\d+) min$',
      ["{1}/{2} min", "{1}/{2} min", "{1}/{2} دقيقة"]),
  _P(r'^(\d+) min$', ["{1} min", "{1} min", "{1} دقيقة"]),
  _P(r'^(\d+) minutes$', ["{1} minutes", "{1} minutes", "{1} دقيقة"]),
  _P(r'^(\d+)h (\d+)min$', ["{1}h {2}min", "{1}h {2}min", "{1}س {2}د"]),
  _P(r'^(\d+) days$', ["{1} jours", "{1} days", "{1} أيام"]),
  _P(r'^(?:niveau|level) (\d+)$',
      ["Niveau {1}", "Level {1}", "المستوى {1}"]),
  _P(r'^niv\. (\S+)$', ["Niv. {1}", "Lvl. {1}", "مس. {1}"]),
  _P(r'^hello, (.+)!$',
      ["Bonjour, {1} !", "Hello, {1}!", "مرحباً، {1} !"]),
  _P(r'^salut (.+) !$', ["Salut {1} !", "Hi {1}!", "مرحباً {1} !"]),
  _P(r'^ta position : #(\d+)$',
      ["Ta position : #{1}", "Your rank: #{1}", "ترتيبك: #{1}"]),
  _P(r'^objectif : (.+)$',
      ["Objectif : {1}", "Goal: {1}", "الهدف: {1}"], true),
  _P(r'^au moins (\d+) min par jour pendant (\d+) jours$', [
    "Au moins {1} min par jour pendant {2} jours",
    "At least {1} min per day for {2} days",
    "{1} دقيقة على الأقل يومياً لمدة {2} يوماً"
  ]),
  _P(r'^premier a atteindre (\d+) min$', [
    "Premier à atteindre {1} min",
    "First to reach {1} min",
    "الأول في بلوغ {1} دقيقة"
  ]),
  _P(r'^voulez-vous supprimer "(.+)" \?$', [
    "Voulez-vous supprimer \"{1}\" ?",
    "Do you want to delete \"{1}\"?",
    "هل تريد حذف \"{1}\"؟"
  ]),
  _P(r'^voulez-vous supprimer (.+) de vos amis \?$', [
    "Voulez-vous supprimer {1} de vos amis ?",
    "Do you want to remove {1} from your friends?",
    "هل تريد إزالة {1} من أصدقائك؟"
  ]),
  _P(r'^aujourd.hui : (.+)$',
      ["Aujourd'hui : {1}", "Today: {1}", "اليوم: {1}"], true),
  _P(r'^seances : (.+)$',
      ["Séances : {1}", "Sessions: {1}", "الجلسات: {1}"]),
  _P(r'^temps total : (.+)$',
      ["Temps total : {1}", "Total time: {1}", "الوقت الإجمالي: {1}"], true),
  _P(r'^actuellement visible par : (.+)$', [
    "Actuellement visible par : {1}",
    "Currently visible to: {1}",
    "مرئي حالياً لـ: {1}"
  ], true),
  _P(r'^le son s.arretera a (.+)$', [
    "Le son s'arrêtera à {1}",
    "Sound will stop at {1}",
    "سيتوقف الصوت عند {1}"
  ]),
  _P(r'^demandes \((\d+)\)$',
      ["Demandes ({1})", "Requests ({1})", "الطلبات ({1})"]),
  _P(r'^membres \((\d+)\)$',
      ["Membres ({1})", "Members ({1})", "الأعضاء ({1})"]),
  _P(r'^nouveau badge : (.+)$',
      ["Nouveau badge : {1}", "New badge: {1}", "شارة جديدة: {1}"]),
  _P(r'^obtenu ! \(\+(\d+) xp\)$', [
    "Obtenu ! (+{1} XP)",
    "Earned! (+{1} XP)",
    "تم الحصول عليها! (+{1} نقطة خبرة)"
  ]),
  _P(r'^personne n.a encore etudie sur (.+)\.$', [
    "Personne n'a encore étudié sur {1}.",
    "Nobody has studied {1} yet.",
    "لم يدرس أحد {1} بعد."
  ], true),
  _P(r'^7 derniers jours : (.+)$', [
    "7 derniers jours : {1}",
    "Last 7 days: {1}",
    "آخر 7 أيام: {1}"
  ]),
  _P(r'^entre (\d+) et (\d+)$',
      ["Entre {1} et {2}", "Between {1} and {2}", "بين {1} و{2}"]),
  _P(r'^travail . cycle (\d+)$',
      ["Travail · Cycle {1}", "Work · Cycle {1}", "عمل · دورة {1}"]),
  _P(r'^(.+) \(moi\)$', ["{1} (moi)", "{1} (me)", "{1} (أنا)"]),
];

const _from = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿÀÂÄÁÃÅÇÉÈÊËÍÌÎÏÑÓÒÔÖÕÚÙÛÜÝ';
const _to = 'aaaaaaceeeeiiiinooooouuuuyyAAAAAACEEEEIIIINOOOOOUUUUY';
final RegExp _hasLetter = RegExp(r'[A-Za-z]');
final RegExp _spaces = RegExp(r'\s+');

// Enleve les accents sans changer la longueur du texte
String _fold(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    final i = _from.indexOf(ch);
    if (i >= 0) {
      b.write(_to[i]);
    } else if (r == 0x2019 || r == 0x2018 || r == 0x60) {
      b.write("'");
    } else if (r == 0x201C || r == 0x201D) {
      b.write('"');
    } else if (r == 0xA0) {
      b.write(' ');
    } else {
      b.write(ch);
    }
  }
  return b.toString();
}

String _key(String s) => _fold(s).toLowerCase().replaceAll(_spaces, ' ').trim();

Map<String, List<String>>? _idx;
final Map<String, String?> _cache = {};

void _build() {
  final m = <String, List<String>>{};
  for (final t in kExtra) {
    m[_key(t[0])] = t;
    m[_key(t[1])] = t;
  }
  kDict.forEach((k, v) {
    final t = [k, v[0], v[1]];
    m.putIfAbsent(_key(k), () => t);
    m.putIfAbsent(_key(v[0]), () => t);
  });
  _idx = m;
}

/// Traduit [s] (francais ou anglais) vers [lang] ('fr', 'en', 'ar').
/// Retourne null si rien n'est trouve.
String? trExtra(String s, String lang) {
  if (s.isEmpty || !_hasLetter.hasMatch(s)) return null;
  final ck = '$lang|$s';
  if (_cache.containsKey(ck)) return _cache[ck];
  if (_cache.length > 4000) _cache.clear();

  final idx = lang == 'ar' ? 2 : (lang == 'en' ? 1 : 0);
  if (_idx == null) _build();
  String? out;
  final k = _key(s);
  final t = _idx![k];
  if (t != null) {
    if (idx == 0) {
      out = (k == _key(t[0])) ? null : t[0];
    } else {
      out = t[idx];
    }
  } else {
    final f = s.replaceAll('\u00A0', ' ');
    for (final p in _pats) {
      final mt = p.re.firstMatch(f);
      if (mt == null) continue;
      var o = p.t[idx];
      for (var i = 1; i <= mt.groupCount; i++) {
        var g = mt.group(i) ?? '';
        if (p.rec) g = trExtra(g, lang) ?? g;
        o = o.replaceAll('{$i}', g);
      }
      out = o;
      break;
    }
  }
  _cache[ck] = out;
  return out;
}

const Map<String, String> _cls = {
  'a': 'aA\u00E0\u00E2\u00E4\u00E1\u00E3\u00E5\u00C0\u00C2\u00C4\u00C1\u00C3\u00C5',
  'e': 'eE\u00E9\u00E8\u00EA\u00EB\u00C9\u00C8\u00CA\u00CB',
  'i': 'iI\u00ED\u00EC\u00EE\u00EF\u00CD\u00CC\u00CE\u00CF',
  'o': 'oO\u00F3\u00F2\u00F4\u00F6\u00F5\u00D3\u00D2\u00D4\u00D6\u00D5',
  'u': 'uU\u00FA\u00F9\u00FB\u00FC\u00DA\u00D9\u00DB\u00DC',
  'c': 'cC\u00E7\u00C7',
  'n': 'nN\u00F1\u00D1',
  'y': 'yY\u00FD\u00FF\u00DD',
};

// Rend un motif insensible aux accents
String _accentRx(String src) {
  final b = StringBuffer();
  for (var i = 0; i < src.length; i++) {
    final ch = src[i];
    if (ch == '\\') {
      b.write(ch);
      if (i + 1 < src.length) {
        b.write(src[i + 1]);
        i++;
      }
      continue;
    }
    final c = _cls[ch.toLowerCase()];
    b.write(c == null ? ch : '[$c]');
  }
  return b.toString();
}

