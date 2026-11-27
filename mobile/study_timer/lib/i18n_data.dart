// Dictionnaire francais -> [English, Arabic]
final Map<String, List<String>> kDict = {
  // Navigation
  "Accueil": ["Home", "الرئيسية"],
  "Timer": ["Timer", "المؤقت"],
  "Statistiques": ["Statistics", "الإحصائيات"],
  "Stats": ["Stats", "الإحصاءات"],
  "Challenges": ["Challenges", "التحديات"],
  "Defis": ["Challenges", "التحديات"],
  "Badges": ["Badges", "الشارات"],
  "Amis": ["Friends", "الأصدقاء"],
  "Classement": ["Leaderboard", "الترتيب"],
  "Planificateur": ["Planner", "المخطِّط"],
  "Mon profil": ["My profile", "ملفي الشخصي"],
  "Ambiances sonores": ["Ambient sounds", "أجواء صوتية"],
  "Study Rooms": ["Study Rooms", "غرف الدراسة"],

  // Connexion / inscription
  "Cree ton compte": ["Create your account", "أنشئ حسابك"],
  "Connecte-toi": ["Sign in", "سجّل الدخول"],
  "Prenom": ["First name", "الاسم"],
  "Nom": ["Last name", "اللقب"],
  "Pseudonyme": ["Username", "اسم المستخدم"],
  "Pays (ex: TN)": ["Country (e.g. TN)", "البلد (مثال: TN)"],
  "Email": ["Email", "البريد الإلكتروني"],
  "Mot de passe": ["Password", "كلمة المرور"],
  "S'inscrire": ["Sign up", "إنشاء حساب"],
  "Se connecter": ["Sign in", "تسجيل الدخول"],
  "J'ai deja un compte": ["I already have an account", "لدي حساب بالفعل"],
  "Pas de compte ? S'inscrire": [
    "No account? Sign up",
    "ليس لديك حساب؟ أنشئ واحداً"
  ],
  "Champ obligatoire": ["Required field", "حقل إلزامي"],
  "Email invalide": ["Invalid email", "بريد إلكتروني غير صالح"],
  "6 caracteres minimum": ["6 characters minimum", "6 أحرف على الأقل"],
  "Serveur inaccessible. Verifie que le backend tourne.": [
    "Server unreachable. Check that the backend is running.",
    "تعذّر الوصول إلى الخادم. تأكد من تشغيل الخادم."
  ],
  "Erreur": ["Error", "خطأ"],
  "Email et pseudonyme obligatoires.": [
    "Email and username are required.",
    "البريد الإلكتروني واسم المستخدم إلزاميان."
  ],
  "Mot de passe: 6 caracteres minimum.": [
    "Password: 6 characters minimum.",
    "كلمة المرور: 6 أحرف على الأقل."
  ],
  "Cet email est deja utilise.": [
    "This email is already in use.",
    "هذا البريد الإلكتروني مستخدم بالفعل."
  ],
  "Ce pseudonyme est deja utilise.": [
    "This username is already taken.",
    "اسم المستخدم هذا مستخدم بالفعل."
  ],
  "Email ou mot de passe incorrect.": [
    "Incorrect email or password.",
    "البريد الإلكتروني أو كلمة المرور غير صحيحة."
  ],

  // Accueil
  "Niveau": ["Level", "المستوى"],
  "Niv.": ["Lvl.", "مس."],
  "Semaine, mois et general": [
    "Week, month and overall",
    "الأسبوع والشهر والعام"
  ],
  "Inviter, accepter, classement entre amis": [
    "Invite, accept, friends leaderboard",
    "ادعُ، اقبل، ترتيب الأصدقاء"
  ],
  "Taches, calendrier, retards": [
    "Tasks, calendar, overdue",
    "المهام، التقويم، المتأخرة"
  ],
  "Etudie avec les autres, chat en direct": [
    "Study with others, live chat",
    "ادرس مع الآخرين، دردشة مباشرة"
  ],
  "Pluie, foret, bruit blanc, lo-fi...": [
    "Rain, forest, white noise, lo-fi...",
    "مطر، غابة، ضجيج أبيض، لو-فاي..."
  ],
  "Modifier mes infos, theme sombre": [
    "Edit my info, dark theme",
    "تعديل معلوماتي، المظهر الداكن"
  ],

  // Timer
  "Nouvelle matiere": ["New subject", "مادة جديدة"],
  "Annuler": ["Cancel", "إلغاء"],
  "Ajouter": ["Add", "إضافة"],
  "Terminer la seance ?": ["End the session?", "إنهاء الجلسة؟"],
  "Une seance de moins d'1 minute n'est pas comptee.": [
    "A session shorter than 1 minute is not counted.",
    "الجلسة التي تقل عن دقيقة واحدة لا تُحتسب."
  ],
  "Continuer": ["Continue", "متابعة"],
  "Terminer": ["End", "إنهاء"],
  "Focus": ["Focus", "تركيز"],
  "Pomodoro": ["Pomodoro", "بومودورو"],
  "Chrono": ["Stopwatch", "ساعة إيقاف"],
  "Stopwatch": ["Stopwatch", "ساعة إيقاف"],
  "Duree cible (minutes)": [
    "Target duration (minutes)",
    "المدة المستهدفة (دقائق)"
  ],
  "25 min de travail, puis 5 min de pause (en boucle).": [
    "25 min of work, then 5 min break (repeating).",
    "25 دقيقة عمل ثم 5 دقائق راحة (بالتكرار)."
  ],
  "Chronometre libre, sans objectif.": [
    "Free stopwatch, no goal.",
    "ساعة إيقاف حرة، بدون هدف."
  ],
  "Matiere": ["Subject", "المادة"],
  "Sans matiere": ["No subject", "بدون مادة"],
  "Demarrer": ["Start", "ابدأ"],
  "Seance validee !": ["Session validated!", "تم اعتماد الجلسة!"],
  "Seance non comptee": ["Session not counted", "لم تُحتسب الجلسة"],
  "min etudiees": ["min studied", "دقيقة دراسة"],
  "Il faut au moins 1 minute pour compter.": [
    "It takes at least 1 minute to count.",
    "يلزم دقيقة واحدة على الأقل لتُحتسب."
  ],
  "EN PAUSE": ["PAUSED", "متوقف مؤقتاً"],
  "Objectif atteint !": ["Goal reached!", "تم بلوغ الهدف!"],
  "Objectif": ["Goal", "الهدف"],
  "Travail": ["Work", "عمل"],
  "cycle": ["cycle", "دورة"],
  "Pause": ["Pause", "إيقاف مؤقت"],
  "Reprendre": ["Resume", "استئناف"],
  "Total": ["Total", "المجموع"],
  "action(s) en attente de synchronisation": [
    "action(s) waiting to sync",
    "إجراء(ات) بانتظار المزامنة"
  ],
  "Mode hors ligne : tes actions seront synchronisees plus tard.": [
    "Offline mode: your actions will sync later.",
    "وضع عدم الاتصال: ستتم مزامنة إجراءاتك لاحقاً."
  ],
  "Erreur de synchronisation.": ["Sync error.", "خطأ في المزامنة."],
  "Tu as etudie": ["You studied", "لقد درست"],
  "minutes": ["minutes", "دقيقة"],
  "Bravo !": ["Well done!", "أحسنت!"],
  "Pause !": ["Break time!", "وقت الاستراحة!"],
  "25 minutes de travail terminees. Repose-toi 5 minutes.": [
    "25 minutes of work done. Rest for 5 minutes.",
    "انتهت 25 دقيقة من العمل. استرح 5 دقائق."
  ],
  "Au travail !": ["Back to work!", "لنعد إلى العمل!"],
  "Pause terminee, on reprend.": [
    "Break over, let us resume.",
    "انتهت الاستراحة، لنكمل."
  ],
  "Une seance est deja en cours.": [
    "A session is already in progress.",
    "هناك جلسة جارية بالفعل."
  ],
  "Une seance est deja en cours (onglet Timer).": [
    "A session is already in progress (Timer tab).",
    "هناك جلسة جارية بالفعل (تبويب المؤقت)."
  ],
  "Duree cible invalide (1 a 720 minutes).": [
    "Invalid target duration (1 to 720 minutes).",
    "مدة مستهدفة غير صالحة (من 1 إلى 720 دقيقة)."
  ],
  "Matiere introuvable.": ["Subject not found.", "المادة غير موجودة."],
  "La seance est deja en pause.": [
    "The session is already paused.",
    "الجلسة متوقفة مؤقتاً بالفعل."
  ],
  "Aucune seance active.": ["No active session.", "لا توجد جلسة نشطة."],
  "La seance n'est pas en pause.": [
    "The session is not paused.",
    "الجلسة ليست متوقفة مؤقتاً."
  ],
  "Seance introuvable.": ["Session not found.", "الجلسة غير موجودة."],
  "Nom obligatoire.": ["Name is required.", "الاسم إلزامي."],
  "Cette matiere existe deja.": [
    "This subject already exists.",
    "هذه المادة موجودة بالفعل."
  ],

  // Statistiques
  "Aujourd'hui": ["Today", "اليوم"],
  "7 jours": ["7 days", "7 أيام"],
  "Seances": ["Sessions", "الجلسات"],
  "Duree moyenne": ["Average duration", "متوسط المدة"],
  "Serie": ["Streak", "السلسلة"],
  "7 derniers jours (minutes)": ["Last 7 days (minutes)", "آخر 7 أيام (دقائق)"],
  "7 derniers jours": ["Last 7 days", "آخر 7 أيام"],
  "Par matiere": ["By subject", "حسب المادة"],
  "Pas encore de seance validee.": [
    "No validated session yet.",
    "لا توجد جلسة معتمدة بعد."
  ],
  "Historique": ["History", "السجل"],
  "Aucune seance pour le moment.": [
    "No sessions yet.",
    "لا توجد جلسات حالياً."
  ],
  "Reessayer": ["Retry", "إعادة المحاولة"],

  // Challenges
  "Objectif de temps": ["Time goal", "هدف زمني"],
  "Course de vitesse": ["Speed race", "سباق السرعة"],
  "Bataille de classement": ["Ranking battle", "معركة الترتيب"],
  "Serie quotidienne": ["Daily streak", "سلسلة يومية"],
  "Atteins un objectif de minutes pendant la periode.": [
    "Reach a minutes goal during the period.",
    "حقّق هدفاً من الدقائق خلال الفترة."
  ],
  "Le premier a atteindre l'objectif gagne.": [
    "The first to reach the goal wins.",
    "أول من يبلغ الهدف يفوز."
  ],
  "Classement selon le temps d'etude total.": [
    "Ranking by total study time.",
    "الترتيب حسب إجمالي وقت الدراسة."
  ],
  "Etudie au moins X minutes chaque jour.": [
    "Study at least X minutes every day.",
    "ادرس X دقيقة على الأقل كل يوم."
  ],
  "A venir": ["Upcoming", "قادم"],
  "En cours": ["In progress", "جارٍ"],
  "Termine": ["Ended", "منتهٍ"],
  "Creer": ["Create", "إنشاء"],
  "Rejoindre": ["Join", "انضمام"],
  "Challenge cree !": ["Challenge created!", "تم إنشاء التحدي!"],
  "Tu as rejoint le challenge !": [
    "You joined the challenge!",
    "لقد انضممت إلى التحدي!"
  ],
  "Rejoindre un challenge": ["Join a challenge", "الانضمام إلى تحدٍّ"],
  "Code (6 caracteres)": ["Code (6 characters)", "الرمز (6 أحرف)"],
  "Aucun challenge pour le moment.": [
    "No challenges yet.",
    "لا توجد تحديات حالياً."
  ],
  "Cree-en un ou rejoins-en avec un code.": [
    "Create one or join with a code.",
    "أنشئ تحدياً أو انضم برمز."
  ],
  "participant(s)": ["participant(s)", "مشارك(ين)"],
  "Nouveau challenge": ["New challenge", "تحدٍّ جديد"],
  "Titre": ["Title", "العنوان"],
  "Type": ["Type", "النوع"],
  "Minutes minimum par jour": [
    "Minimum minutes per day",
    "الحد الأدنى من الدقائق يومياً"
  ],
  "Objectif (minutes)": ["Goal (minutes)", "الهدف (دقائق)"],
  "Duree (jours)": ["Duration (days)", "المدة (أيام)"],
  "Creer le challenge": ["Create challenge", "إنشاء التحدي"],
  "Code:": ["Code:", "الرمز:"],
  "Code copie": ["Code copied", "تم نسخ الرمز"],
  "Premier a atteindre": ["First to reach", "الأول في بلوغ"],
  "Classement par temps d'etude": [
    "Ranking by study time",
    "الترتيب حسب وقت الدراسة"
  ],
  "Au moins": ["At least", "على الأقل"],
  "par jour pendant": ["per day for", "يومياً لمدة"],
  "jours": ["days", "أيام"],
  "Titre obligatoire.": ["Title is required.", "العنوان إلزامي."],
  "Objectif invalide.": ["Invalid goal.", "هدف غير صالح."],
  "La date de fin doit etre apres le debut.": [
    "The end date must be after the start.",
    "يجب أن يكون تاريخ النهاية بعد البداية."
  ],
  "Duree maximale: 365 jours.": [
    "Maximum duration: 365 days.",
    "المدة القصوى: 365 يوماً."
  ],
  "Challenge introuvable.": ["Challenge not found.", "التحدي غير موجود."],
  "Ce challenge est termine.": [
    "This challenge has ended.",
    "انتهى هذا التحدي."
  ],
  "Les inscriptions sont closes.": [
    "Registrations are closed.",
    "التسجيل مغلق."
  ],
  "Tu participes deja a ce challenge.": [
    "You are already in this challenge.",
    "أنت مشارك بالفعل في هذا التحدي."
  ],
  "Tu ne participes pas a ce challenge.": [
    "You are not in this challenge.",
    "أنت لست مشاركاً في هذا التحدي."
  ],

  // Amis
  "Demandes": ["Requests", "الطلبات"],
  "Chercher": ["Search", "بحث"],
  "Pas encore d'amis.": ["No friends yet.", "لا يوجد أصدقاء بعد."],
  "Va dans l'onglet Chercher pour en inviter.": [
    "Go to the Search tab to invite some.",
    "انتقل إلى تبويب بحث لدعوة أصدقاء."
  ],
  "Supprimer": ["Delete", "حذف"],
  "Ami supprime": ["Friend removed", "تم حذف الصديق"],
  "Fermer": ["Close", "إغلاق"],
  "Recues": ["Received", "المستلمة"],
  "Envoyees": ["Sent", "المرسلة"],
  "Aucune invitation recue.": [
    "No invitations received.",
    "لا توجد دعوات مستلمة."
  ],
  "Aucune invitation en attente.": [
    "No pending invitations.",
    "لا توجد دعوات معلّقة."
  ],
  "En attente": ["Pending", "قيد الانتظار"],
  "Invitation annulee": ["Invitation cancelled", "تم إلغاء الدعوة"],
  "Ami ajoute !": ["Friend added!", "تمت إضافة الصديق!"],
  "Accepter": ["Accept", "قبول"],
  "Refuser": ["Decline", "رفض"],
  "Ecris au moins 2 caracteres.": [
    "Type at least 2 characters.",
    "اكتب حرفين على الأقل."
  ],
  "Aucun utilisateur trouve.": ["No user found.", "لم يتم العثور على مستخدم."],
  "Inviter": ["Invite", "دعوة"],
  "Envoyee": ["Sent", "مرسلة"],
  "Semaine": ["Week", "أسبوع"],
  "Mois": ["Month", "شهر"],
  "General": ["Overall", "عام"],
  "ami(s) gardent leurs statistiques privees.": [
    "friend(s) keep their statistics private.",
    "أصدقاء يحتفظون بإحصاءاتهم خاصة."
  ],
  "Utilisateur introuvable.": ["User not found.", "المستخدم غير موجود."],
  "Tu ne peux pas t'inviter toi-meme.": [
    "You cannot invite yourself.",
    "لا يمكنك دعوة نفسك."
  ],
  "Vous etes deja amis.": ["You are already friends.", "أنتما صديقان بالفعل."],
  "Invitation deja envoyee.": [
    "Invitation already sent.",
    "تم إرسال الدعوة مسبقاً."
  ],
  "Invitation introuvable.": ["Invitation not found.", "الدعوة غير موجودة."],
  "Relation introuvable.": ["Relationship not found.", "العلاقة غير موجودة."],
  "Les statistiques de cet utilisateur sont privees.": [
    "This user's statistics are private.",
    "إحصاءات هذا المستخدم خاصة."
  ],
  "Periode invalide (weekly, monthly, all).": [
    "Invalid period (weekly, monthly, all).",
    "فترة غير صالحة (weekly, monthly, all)."
  ],

  // Confidentialite / profil / classement
  "Confidentialite": ["Privacy", "الخصوصية"],
  "Qui peut voir mes statistiques ?": [
    "Who can see my statistics?",
    "من يمكنه رؤية إحصاءاتي؟"
  ],
  "Moi seulement": ["Only me", "أنا فقط"],
  "Mes amis": ["My friends", "أصدقائي"],
  "Tout le monde": ["Everyone", "الجميع"],
  "Apparaitre dans le classement general": [
    "Appear in the overall leaderboard",
    "الظهور في الترتيب العام"
  ],
  "Chargement...": ["Loading...", "جارٍ التحميل..."],
  "Valeur invalide (Private, Friends, Public).": [
    "Invalid value (Private, Friends, Public).",
    "قيمة غير صالحة (Private, Friends, Public)."
  ],
  "Profil mis a jour": ["Profile updated", "تم تحديث الملف الشخصي"],
  "Enregistrer": ["Save", "حفظ"],
  "Apparence": ["Appearance", "المظهر"],
  "Auto": ["Auto", "تلقائي"],
  "Clair": ["Light", "فاتح"],
  "Sombre": ["Dark", "داكن"],
  "Deconnexion": ["Log out", "تسجيل الخروج"],
  "Langue": ["Language", "اللغة"],
  "Ton rang": ["Your rank", "ترتيبك"],
  "Personne n'a encore etudie sur cette periode.": [
    "Nobody has studied during this period yet.",
    "لم يدرس أحد خلال هذه الفترة بعد."
  ],
  "(moi)": ["(me)", "(أنا)"],

  // Planificateur
  "A faire": ["To do", "للإنجاز"],
  "Calendrier": ["Calendar", "التقويم"],
  "Terminees": ["Done", "المنتهية"],
  "Tache": ["Task", "مهمة"],
  "Modifier": ["Edit", "تعديل"],
  "Impossible de demarrer la seance.": [
    "Unable to start the session.",
    "تعذّر بدء الجلسة."
  ],
  "En retard": ["Overdue", "متأخرة"],
  "Aucune tache a venir. Appuie sur + pour en ajouter.": [
    "No upcoming tasks. Tap + to add one.",
    "لا توجد مهام قادمة. اضغط + للإضافة."
  ],
  "Rien de prevu ce jour.": [
    "Nothing planned for this day.",
    "لا شيء مخطط لهذا اليوم."
  ],
  "tache(s)": ["task(s)", "مهمة(مهام)"],
  "Aucune tache terminee pour le moment.": [
    "No completed tasks yet.",
    "لا توجد مهام منتهية بعد."
  ],
  "Nouvelle tache": ["New task", "مهمة جديدة"],
  "Modifier la tache": ["Edit task", "تعديل المهمة"],
  "Duree estimee (minutes)": [
    "Estimated duration (minutes)",
    "المدة المقدّرة (دقائق)"
  ],
  "Priorite": ["Priority", "الأولوية"],
  "Basse": ["Low", "منخفضة"],
  "Moyenne": ["Medium", "متوسطة"],
  "Haute": ["High", "عالية"],
  "Entre 1 et 720": ["Between 1 and 720", "بين 1 و720"],
  "Tache introuvable.": ["Task not found.", "المهمة غير موجودة."],
  "Titre trop long (120 caracteres max).": [
    "Title too long (120 characters max).",
    "العنوان طويل جداً (120 حرفاً كحد أقصى)."
  ],
  "Duree estimee invalide (1 a 720 minutes).": [
    "Invalid estimated duration (1 to 720 minutes).",
    "مدة مقدّرة غير صالحة (من 1 إلى 720 دقيقة)."
  ],

  // Study Rooms
  "Mes salles": ["My rooms", "غرفي"],
  "Publiques": ["Public", "العامة"],
  "Salle": ["Room", "غرفة"],
  "Nouvelle salle": ["New room", "غرفة جديدة"],
  "Nom de la salle": ["Room name", "اسم الغرفة"],
  "Salle publique": ["Public room", "غرفة عامة"],
  "Tout le monde peut la rejoindre": [
    "Anyone can join",
    "يمكن للجميع الانضمام"
  ],
  "Uniquement avec le code": ["Only with the code", "بالرمز فقط"],
  "Rejoindre avec un code": ["Join with a code", "الانضمام برمز"],
  "proprietaire": ["owner", "المالك"],
  "Tu n'es dans aucune salle.": [
    "You are not in any room.",
    "أنت لست في أي غرفة."
  ],
  "Cree-en une ou rejoins avec un code.": [
    "Create one or join with a code.",
    "أنشئ غرفة أو انضم برمز."
  ],
  "Aucune salle publique pour le moment.": [
    "No public rooms yet.",
    "لا توجد غرف عامة حالياً."
  ],
  "Participants": ["Participants", "المشاركون"],
  "Chat": ["Chat", "الدردشة"],
  "Salle privee: partage ce code": [
    "Private room: share this code",
    "غرفة خاصة: شارك هذا الرمز"
  ],
  "Aujourd'hui:": ["Today:", "اليوم:"],
  "En etude": ["Studying", "يدرس"],
  "En pause": ["On break", "في استراحة"],
  "Hors ligne": ["Offline", "غير متصل"],
  "Aucun message. Dis bonjour !": [
    "No messages. Say hello!",
    "لا توجد رسائل. قل مرحباً!"
  ],
  "Ecris un message...": ["Write a message...", "اكتب رسالة..."],
  "Quitter la salle ?": ["Leave the room?", "مغادرة الغرفة؟"],
  "Quitter": ["Leave", "مغادرة"],
  "Quitter la salle": ["Leave room", "مغادرة الغرفة"],
  "Nom obligatoire (60 caracteres max).": [
    "Name is required (60 characters max).",
    "الاسم إلزامي (60 حرفاً كحد أقصى)."
  ],
  "Salle introuvable.": ["Room not found.", "الغرفة غير موجودة."],
  "Tu es deja dans cette salle.": [
    "You are already in this room.",
    "أنت في هذه الغرفة بالفعل."
  ],
  "Salle pleine.": ["Room is full.", "الغرفة ممتلئة."],
  "Salle privee: utilise le code.": [
    "Private room: use the code.",
    "غرفة خاصة: استخدم الرمز."
  ],
  "Tu n'es pas dans cette salle.": [
    "You are not in this room.",
    "أنت لست في هذه الغرفة."
  ],
  "Message vide.": ["Empty message.", "رسالة فارغة."],
  "Message trop long (500 caracteres max).": [
    "Message too long (500 characters max).",
    "الرسالة طويلة جداً (500 حرف كحد أقصى)."
  ],
  "Trop de messages, ralentis un peu.": [
    "Too many messages, slow down a bit.",
    "رسائل كثيرة، خفّف السرعة قليلاً."
  ],

  // Badges
  "au total": ["in total", "في المجموع"],
  "pour le niveau": ["for level", "للمستوى"],
  "Obtenu !": ["Earned!", "تم الحصول عليها!"],
  "Nouveau badge :": ["New badge:", "شارة جديدة:"],
  "seance(s)": ["session(s)", "جلسة(جلسات)"],
  "seance(s) de nuit": ["night session(s)", "جلسات ليلية"],
  "jour(s)": ["day(s)", "يوم(أيام)"],
  "Termine ta premiere seance": [
    "Finish your first session",
    "أنهِ جلستك الأولى"
  ],
  "Etudie 10 heures au total": [
    "Study 10 hours in total",
    "ادرس 10 ساعات في المجموع"
  ],
  "5 seances de nuit (22h-5h)": [
    "5 night sessions (10pm-5am)",
    "5 جلسات ليلية (22:00-05:00)"
  ],
  "7 jours consecutifs d'etude": [
    "7 consecutive study days",
    "7 أيام دراسة متتالية"
  ],
  "Etudie 100 heures au total": [
    "Study 100 hours in total",
    "ادرس 100 ساعة في المجموع"
  ],

  // Ambiances sonores
  "Volume": ["Volume", "مستوى الصوت"],
  "Arret automatique": ["Auto stop", "إيقاف تلقائي"],
  "Non": ["Off", "لا"],
  "Le son s'arretera a": ["Sound will stop at", "سيتوقف الصوت عند"],
  "Arreter le son": ["Stop sound", "إيقاف الصوت"],
  "Pluie": ["Rain", "مطر"],
  "Pluie douce avec gouttes": ["Soft rain with drops", "مطر هادئ مع قطرات"],
  "Foret": ["Forest", "غابة"],
  "Vent dans les arbres et oiseaux": [
    "Wind in the trees and birds",
    "رياح بين الأشجار وطيور"
  ],
  "Cheminee": ["Fireplace", "مدفأة"],
  "Feu qui crepite": ["Crackling fire", "نار متقطعة"],
  "Bruit blanc": ["White noise", "ضجيج أبيض"],
  "Masque les bruits autour": [
    "Masks surrounding noise",
    "يحجب الضوضاء المحيطة"
  ],
  "Bruit rose": ["Pink noise", "ضجيج وردي"],
  "Plus doux et equilibre": ["Softer and balanced", "أنعم ومتوازن"],
  "Bruit brun": ["Brown noise", "ضجيج بني"],
  "Grave et profond": ["Deep and low", "عميق وغليظ"],
  "Accords doux en boucle": ["Soft chords in a loop", "أوتار ناعمة متكررة"],
  "Lecture impossible sur cet appareil.": [
    "Playback not possible on this device.",
    "تعذّر التشغيل على هذا الجهاز."
  ],
};
