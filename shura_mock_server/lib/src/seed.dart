import 'db.dart';

const demoEmail = 'mohammad@shura.demo';
const demoPassword = 'Shura@2026';

void seed(MockDb db) {
  void user(String id, String name, String email, {String pass = 'Shura@2026', String short = ''}) =>
      db.users[id] = MUser(id, name, email, pass, short: short);

  user('u1', 'Mohammad Douba', demoEmail, pass: demoPassword, short: 'MD');
  user('u2', 'Rana Haddad', 'rana@shura.demo', short: 'RH');
  user('u3', 'Omar Khatib', 'omar@shura.demo', short: 'OK');
  user('u4', 'Lina Saleh', 'lina@shura.demo', short: 'LS');
  user('u5', 'Yousef Ali', 'yousef@shura.demo', short: 'YA');
  user('u6', 'Sara Nasser', 'sara@shura.demo', short: 'SN');
  user('u7', 'Kenji Sato', 'kenji@shura.demo', short: 'KS');

  db.workspaces['w1'] = MWorkspace('w1', 'مجلس التطوير', 'المكتب الرئيسي', ['u1', 'u2', 'u3', 'u4', 'u5', 'u6']);
  db.workspaces['w2'] = MWorkspace('w2', 'Shura Product Team', 'Remote', ['u1', 'u2', 'u5', 'u7']);
  db.workspaces['w3'] = MWorkspace('w3', 'لجنة الجودة', 'فرع الشمال', ['u1', 'u4', 'u6']);
  for (final u in db.users.keys) {
    db.selectedWs[u] = 'w1';
  }

  // ---------------------------------------------------------------- w1 tree
  void folder(String id, String ws, String? parent, String name, {bool private = false}) =>
      db.folders[id] = MFolder(id, ws, parent, name, private: private);

  folder('f1', 'w1', null, 'خطة 2027');
  folder('f2', 'w1', null, 'محاضر الاجتماعات');
  folder('f3', 'w1', null, 'السياسات والإجراءات');
  folder('f4', 'w1', null, 'التصاميم');
  folder('f5', 'w1', null, 'الموارد البشرية', private: true);
  folder('f11', 'w1', 'f1', 'الربع الأول');
  folder('f12', 'w1', 'f1', 'الميزانية');
  folder('f21', 'w1', 'f2', 'اجتماعات ديسمبر');

  // ---------------------------------------------------------------- w2 tree
  folder('g1', 'w2', null, 'Roadmap');
  folder('g2', 'w2', null, 'Research');
  folder('g3', 'w2', null, 'Releases');

  // ---------------------------------------------------------------- w3 tree
  folder('h1', 'w3', null, 'معايير الجودة');
  folder('h2', 'w3', null, 'التقارير الشهرية');

  void page(String id, String ws, String folder, String name, String type,
          {String text = '', required String by, required DateTime at, String? editor, DateTime? edited, int views = 0, int edits = 0, bool locked = false}) =>
      db.pages[id] = MPage(id, ws, folder, name, type,
          text: text, creator: by, created: at, editor: editor, edited: edited, views: views, edits: edits, locked: locked);

  page('p1', 'w1', 'f1', 'رؤية المنتج لعام 2027', 'text',
      text: _vision, by: 'u2', at: db.ago(days: 40), editor: 'u3', edited: db.ago(hours: 3), views: 128, edits: 17);
  page('p2', 'w1', 'f21', 'محضر اجتماع اللجنة التوجيهية', 'text',
      text: _minutes, by: 'u4', at: db.ago(days: 2), editor: 'u4', edited: db.ago(days: 1, hours: 2), views: 46, edits: 4);
  page('p3', 'w1', 'f3', 'سياسة العمل عن بعد', 'text',
      text: _remote, by: 'u5', at: db.ago(days: 90), editor: 'u2', edited: db.ago(days: 12), views: 311, edits: 9, locked: true);
  page('p4', 'w1', 'f12', 'ميزانية الربع الأول.xlsx', 'xlsx', by: 'u3', at: db.ago(days: 8), views: 22, edits: 2);
  page('p5', 'w1', 'f1', 'العرض التقديمي للمجلس.pptx', 'pptx', by: 'u2', at: db.ago(days: 6), views: 35);
  page('p6', 'w1', 'f3', 'دليل الموظف الجديد.pdf', 'pdf', by: 'u6', at: db.ago(days: 120), views: 402);
  page('p7', 'w1', 'f11', 'أهداف الربع الأول', 'text', text: _q1, by: 'u1', at: db.ago(days: 15), editor: 'u2', edited: db.ago(days: 4), views: 64, edits: 11);
  page('p8', 'w1', 'f4', 'نماذج الواجهة الجديدة', 'googleDrive',
      text: 'https://drive.google.com/file/d/demo/preview', by: 'u5', at: db.ago(days: 5), views: 18);
  page('p9', 'w1', 'f2', 'جدول اجتماعات يناير.docx', 'docx', by: 'u4', at: db.ago(days: 3), views: 12);
  page('p10', 'w1', 'f5', 'خطة التوظيف', 'text', text: _hiring, by: 'u6', at: db.ago(days: 20), views: 9, edits: 3);
  page('p11', 'w1', 'f4', 'شعار الحملة.png', 'png', by: 'u5', at: db.ago(days: 9), views: 40);

  page('q1', 'w2', 'g1', '2027 Roadmap', 'text', text: _roadmap, by: 'u2', at: db.ago(days: 30), editor: 'u7', edited: db.ago(hours: 5), views: 88, edits: 21);
  page('q2', 'w2', 'g2', 'Interview notes: offline reading', 'text', text: _research, by: 'u7', at: db.ago(days: 4), views: 15, edits: 2);
  page('q3', 'w2', 'g3', 'Release 3.1 checklist', 'text', text: _release, by: 'u5', at: db.ago(days: 1), views: 27, edits: 6);
  page('q4', 'w2', 'g2', 'Survey results.xlsx', 'xlsx', by: 'u2', at: db.ago(days: 10), views: 31);

  page('r1', 'w3', 'h1', 'قائمة فحص الجودة', 'text', text: _quality, by: 'u4', at: db.ago(days: 25), views: 52, edits: 5);
  page('r2', 'w3', 'h2', 'تقرير نوفمبر.pdf', 'pdf', by: 'u6', at: db.ago(days: 26), views: 19);

  // ----------------------------------------------------------- discussions
  void disc(String id, String ws, String page, String by, String text, DateTime at, {Set<String>? likes, Set<String>? unread, int state = 0, String type = 'text', String? fileName, String? size}) =>
      db.discussions[id] = MDiscussion(id, ws, page, by, text, at,
          likes: likes, unread: unread, state: state, type: type, fileName: fileName, size: size, url: fileName == null ? null : '/media/$id/$fileName');
  void reply(String id, String d, String by, String text, DateTime at, {Set<String>? likes}) =>
      db.replies[id] = MReply(id, d, by, text, at, likes: likes);

  disc('d1', 'w1', 'p1', 'u3', 'هل نعتمد الوضع الليلي كخيار افتراضي في النسخة القادمة؟ أغلب الطلبات من الفريق الميداني بتشتغل بالليل. @Mohammad شو رأيك؟',
      db.ago(hours: 2, minutes: 10), likes: {'u2', 'u4'}, unread: {'u1'});
  reply('r1', 'd1', 'u2', 'أنا مع الفكرة، بس خلّينا نخلّي الخيار حسب إعداد الجهاز بالبداية.', db.ago(hours: 1, minutes: 50), likes: {'u3'});
  reply('r2', 'd1', 'u4', 'اختبرت النسخة التجريبية على ثلاث أجهزة، القراءة أريح بكتير.', db.ago(hours: 1, minutes: 20));
  reply('r3', 'd1', 'u5', 'لازم نراجع ألوان الروابط بالوضع الليلي، حالياً باهتة شوي.', db.ago(minutes: 42));

  disc('d2', 'w1', 'p1', 'u2', 'أضفت قسم "مؤشرات النجاح" للرؤية. يرجى مراجعة الأرقام قبل اجتماع الخميس.', db.ago(hours: 6),
      likes: {'u1', 'u3', 'u5'}, unread: {'u1'});
  reply('r4', 'd2', 'u1', 'تمام، رقم الاحتفاظ بالمستخدمين طموح بس ممكن. منراجعه سوا.', db.ago(hours: 5, minutes: 30), likes: {'u2'});

  disc('d3', 'w1', 'p2', 'u4', 'تم رفع محضر الاجتماع. يرجى تأكيد بنود المتابعة المسندة لكل شخص قبل نهاية الأسبوع.', db.ago(days: 1, hours: 2),
      likes: {'u6'}, unread: {'u1'});
  reply('r5', 'd3', 'u6', 'بند التدريب عندي، رح جهّز الجدول يوم الأحد.', db.ago(days: 1, hours: 1));
  reply('r6', 'd3', 'u3', 'أنا مسؤول عن عرض الميزانية، جاهز قبل الخميس إن شاء الله.', db.ago(hours: 20));

  disc('d4', 'w1', 'p3', 'u5', 'السياسة صارت مقفلة بعد الموافقة النهائية. أي تعديل لازم يمر عبر لجنة الموارد البشرية.', db.ago(days: 12),
      likes: {'u1', 'u2', 'u3', 'u4'}, state: 1);
  reply('r7', 'd4', 'u2', 'شكراً للجميع على المراجعة 🙏', db.ago(days: 11));

  disc('d5', 'w1', 'p7', 'u1', 'نقلت هدف "تحسين سرعة التطبيق" لأول القائمة لأنه بيأثر على كل الأهداف التانية.', db.ago(days: 4), likes: {'u2'});
  reply('r8', 'd5', 'u2', 'موافقة. @Mohammad ممكن تضيف رقم مستهدف لزمن الفتح؟', db.ago(days: 3, hours: 20));
  reply('r9', 'd5', 'u1', 'أكيد، حطيت 1.5 ثانية كحد أقصى على الأجهزة المتوسطة.', db.ago(days: 3, hours: 18), likes: {'u2', 'u3'});

  disc('d6', 'w1', 'p4', 'u3', 'ملف الميزانية المحدّث مع بند التسويق الجديد.', db.ago(days: 2, hours: 5),
      type: 'file', fileName: 'ميزانية_محدثة.xlsx', size: '84 KB', unread: {'u1'});

  disc('d7', 'w1', 'p2', 'u6', '@Mohammad بنحتاج نسخة من خطة التدريب قبل الاجتماع الجاي.', db.ago(hours: 9), unread: {'u1'}, likes: {'u4'});

  disc('e1', 'w2', 'q1', 'u7', 'Should offline reading ship in 3.1 or wait for 3.2? The interviews say people want it badly. @Mohammad', db.ago(hours: 4),
      likes: {'u2'}, unread: {'u1'});
  reply('s1', 'e1', 'u2', 'I would ship a read-only version first, then add offline replies.', db.ago(hours: 3, minutes: 30), likes: {'u7'});
  reply('s2', 'e1', 'u5', 'QA can cover read-only in this cycle.', db.ago(hours: 2));
  disc('e2', 'w2', 'q3', 'u5', 'Checklist is ready. Two items left: store screenshots and release notes.', db.ago(hours: 7), likes: {'u1', 'u7'}, unread: {'u1'});
  disc('e3', 'w2', 'q2', 'u7', 'Uploaded the raw notes from five interviews.', db.ago(days: 2), type: 'file', fileName: 'interviews.pdf', size: '1.2 MB');

  disc('k1', 'w3', 'r1', 'u4', 'أضفت بند فحص التباين للألوان لكل شاشة جديدة.', db.ago(days: 1), likes: {'u6'}, unread: {'u1'});

  // ---------------------------------------------------------- saved / recent
  db.bookmarks['u1'] = {'p1': 'p', 'p3': 'p', 'f2': 'f', 'p7': 'p', 'q1': 'p', 'r1': 'p'};
  db.history.addAll([
    MHistory('u1', 'w1', 'p1', false, db.ago(minutes: 25)),
    MHistory('u1', 'w1', 'p2', false, db.ago(hours: 2)),
    MHistory('u1', 'w1', 'f12', true, db.ago(hours: 4)),
    MHistory('u1', 'w1', 'p7', false, db.ago(days: 1, hours: 3)),
    MHistory('u1', 'w1', 'p4', false, db.ago(days: 1, hours: 6)),
    MHistory('u1', 'w1', 'p3', false, db.ago(days: 5)),
    MHistory('u1', 'w1', 'p6', false, db.ago(days: 9)),
    MHistory('u1', 'w2', 'q1', false, db.ago(hours: 1)),
    MHistory('u1', 'w2', 'q3', false, db.ago(days: 1)),
    MHistory('u1', 'w3', 'r1', false, db.ago(days: 2)),
  ]);
}

const _vision = '''
<h2>رؤية المنتج لعام 2027</h2>
<p>نريد أن يصبح <b>شورى</b> المكان الذي تتخذ فيه الفرق قراراتها بهدوء ووضوح: نقاش واحد، سياق واحد، وقرار مكتوب يرجع إليه الجميع.</p>
<h3>المحاور الثلاثة</h3>
<ol>
  <li><b>الوضوح:</b> كل صفحة تبدأ بملخص القرار ثم التفاصيل.</li>
  <li><b>السرعة:</b> فتح أي صفحة خلال أقل من ثانية ونصف.</li>
  <li><b>المشاركة:</b> الإشارة إلى الزملاء والرد من الهاتف بدون أي خطوة إضافية.</li>
</ol>
<blockquote>القرار الجيد هو القرار الذي يفهمه من لم يحضر الاجتماع.</blockquote>
<h3>مؤشرات النجاح</h3>
<table>
  <tr><th>المؤشر</th><th>الآن</th><th>الهدف</th></tr>
  <tr><td>نقاشات مغلقة بقرار</td><td>41%</td><td>70%</td></tr>
  <tr><td>زمن فتح الصفحة</td><td>2.8 ث</td><td>1.5 ث</td></tr>
  <tr><td>المستخدمون النشطون أسبوعياً</td><td>320</td><td>600</td></tr>
</table>
<p>للمزيد راجع <a href="https://shurasystem.com">موقع شورى</a> وصفحة أهداف الربع الأول.</p>
''';

const _minutes = '''
<h2>محضر اجتماع اللجنة التوجيهية</h2>
<p><b>الحضور:</b> لينا صالح، رنا حداد، عمر الخطيب، سارة ناصر، محمد دوبا.</p>
<h3>البنود</h3>
<ul>
  <li>مراجعة تقدم أهداف الربع الأول: <b>٦ من ٩</b> على المسار الصحيح.</li>
  <li>اعتماد ميزانية التسويق بعد تعديل بند الإعلانات.</li>
  <li>خطة تدريب الفريق الميداني على النسخة الجديدة.</li>
</ul>
<h3>بنود المتابعة</h3>
<table>
  <tr><th>البند</th><th>المسؤول</th><th>الموعد</th></tr>
  <tr><td>جدول التدريب</td><td>سارة</td><td>الأحد</td></tr>
  <tr><td>عرض الميزانية</td><td>عمر</td><td>الخميس</td></tr>
  <tr><td>نسخة تجريبية للوضع الليلي</td><td>محمد</td><td>الأسبوع القادم</td></tr>
</table>
<p>الاجتماع القادم يوم الخميس الساعة العاشرة صباحاً.</p>
''';

const _remote = '''
<h2>سياسة العمل عن بعد</h2>
<p>تهدف هذه السياسة إلى تنظيم العمل من خارج المكتب بما يحافظ على جودة التواصل.</p>
<ul>
  <li>يومان أسبوعياً كحد أقصى لكل موظف.</li>
  <li>التواجد على قنوات الفريق من ١٠ صباحاً حتى ٣ عصراً.</li>
  <li>الاجتماعات الأسبوعية حضورياً.</li>
</ul>
<blockquote>هذه الصفحة مقفلة بعد الموافقة النهائية.</blockquote>
''';

const _q1 = '''
<h2>أهداف الربع الأول</h2>
<ol>
  <li>تحسين سرعة التطبيق: زمن الفتح أقل من <b>1.5 ثانية</b>.</li>
  <li>إطلاق الوضع الليلي لجميع المستخدمين.</li>
  <li>رفع نسبة النقاشات المغلقة بقرار إلى ٥٠٪.</li>
  <li>تدريب ٤٠ موظفاً من الفريق الميداني.</li>
</ol>
<p>يتم تحديث هذه الصفحة كل يوم أحد.</p>
''';

const _hiring = '''
<h2>خطة التوظيف</h2>
<p>ثلاث وظائف مفتوحة للربع القادم: مطور Flutter، مصمم واجهات، ومسؤول دعم.</p>
''';

const _roadmap = '''
<h2>2027 Roadmap</h2>
<p>One place where a team <b>decides</b>: the page, the discussion, and the decision side by side.</p>
<h3>Now</h3>
<ul><li>Dark mode for everyone</li><li>Faster page opening</li><li>Mentions from the phone</li></ul>
<h3>Next</h3>
<ul><li>Offline reading</li><li>Decision summaries at the top of a page</li></ul>
<blockquote>Ship calm software: fewer screens, clearer words.</blockquote>
''';

const _research = '''
<h2>Interview notes: offline reading</h2>
<p>Five field staff, 30 minutes each. Four of five read pages on the train with poor signal.</p>
<ul><li>They want the last ten pages kept on the phone.</li><li>Replies can wait until they are back online.</li></ul>
''';

const _release = '''
<h2>Release 3.1 checklist</h2>
<ol>
  <li>Smoke test on Android and iOS</li>
  <li>Translations: Arabic, English, Japanese</li>
  <li>Store screenshots</li>
  <li>Release notes</li>
</ol>
''';

const _quality = '''
<h2>قائمة فحص الجودة</h2>
<ul>
  <li>كل شاشة تدعم العربية والإنجليزية واتجاه القراءة الصحيح.</li>
  <li>تباين الألوان لا يقل عن 4.5:1 للنصوص.</li>
  <li>الحركات تحترم إعداد تقليل الحركة في النظام.</li>
</ul>
''';
