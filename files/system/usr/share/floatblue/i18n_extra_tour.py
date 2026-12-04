"""Translations for the Setup tour.

The tour is the first window anyone sees, so every string it can show lives
here rather than in the app: the setup pages, the layout and extension
descriptions, the accent names and the toast and dialog text. One row per
English string, in the order pt_BR, es, ja, ru, uk, so adding a language is a
new column and not a new dict.

Product names (GNOME, macOS, Windows, Android) are not translated: they name
something, not a concept.
"""

from __future__ import annotations

LANGUAGES = ("pt_BR", "es", "ja", "ru", "uk")

# English, pt_BR, es, ja, ru, uk
ROWS = (
    ("GNOME with Flat Remix: eight accents, each with a light and a dark sheet, "
     "and the dock, the tray and the login screen follow it. This is not a "
     "normal Fedora install, so the next page explains how it updates and where "
     "apps come from. After that you pick the accent, decide whether this "
     "machine should skip animations, and turn the dock and tray extensions on "
     "or off.",
     "GNOME com Flat Remix: oito cores de destaque, cada uma com uma folha clara "
     "e uma escura, e a dock, a bandeja e o ecrã de início de sessão seguem-na. "
     "Isto não é uma instalação Fedora normal, por isso a página seguinte "
     "explica como atualiza e de onde vêm as aplicações. Depois escolhes a cor, "
     "decides se esta máquina deve dispensar animações e ligas ou desligas as "
     "extensões da dock e da bandeja.",
     "GNOME con Flat Remix: ocho colores de acento, cada uno con una hoja clara "
     "y una oscura, y el dock, la bandeja y la pantalla de inicio de sesión lo "
     "siguen. Esto no es una instalación normal de Fedora, así que la página "
     "siguiente explica cómo se actualiza y de dónde vienen las aplicaciones. "
     "Después eliges el color, decides si esta máquina debe prescindir de las "
     "animaciones y activas o desactivas las extensiones del dock y de la "
     "bandeja.",
     "GNOME と Flat Remix。8 つのアクセントカラーがあり、それぞれにライトとダークの"
     "シートがあります。ドック、トレイ、ログイン画面もそれに従います。これは通常の "
     "Fedora インストールではないので、次のページで更新の仕組みとアプリの入手先を"
     "説明します。そのあとアクセントカラーを選び、アニメーションを省くかを決め、"
     "ドックとトレイの拡張を切り替えます。",
     "GNOME с Flat Remix: восемь акцентных цветов, каждый со светлой и тёмной "
     "темой, и док, лоток и экран входа следуют за ним. Это не обычная установка "
     "Fedora, поэтому следующая страница объясняет, как идут обновления и откуда "
     "берутся приложения. Затем вы выбираете цвет, решаете, отключать ли "
     "анимации, и включаете или выключаете расширения дока и лотка.",
     "GNOME з Flat Remix: вісім акцентних кольорів, кожен зі світлою й темною "
     "темою, і док, лоток та екран входу слідують за ним. Це не звичайне "
     "встановлення Fedora, тож наступна сторінка пояснює, як відбуваються "
     "оновлення і звідки беруться застосунки. Далі ви обираєте колір, вирішуєте, "
     "чи вимикати анімації, і вмикаєте або вимикаєте розширення дока й лотка."),
    ("Two ideas explain almost every surprise on an immutable desktop.",
     "Duas ideias explicam quase todas as surpresas de um sistema imutável.",
     "Dos ideas explican casi todas las sorpresas de un escritorio inmutable.",
     "不変のデスクトップで驚くことのほとんどは、2 つの考え方で説明できます。",
     "Две идеи объясняют почти все неожиданности неизменяемого рабочего стола.",
     "Дві ідеї пояснюють майже всі несподіванки незмінного робочого столу."),
    ("The system is one image",
     "O sistema é uma imagem",
     "El sistema es una imagen",
     "システムはひとつのイメージ",
     "Система — это один образ",
     "Система — це один образ"),
    ("An update downloads a whole new image and restarts into it. The previous "
     "one stays in the boot menu, so rollback is a keypress, not a reinstall.",
     "Uma atualização descarrega uma imagem nova e reinicia nela. A anterior fica "
     "no menu de arranque, por isso reverter é uma tecla, não uma reinstalação.",
     "Una actualización descarga una imagen nueva y reinicia en ella. La anterior "
     "queda en el menú de arranque, así que volver atrás es una tecla, no una "
     "reinstalación.",
     "更新は新しいイメージを丸ごとダウンロードして、そこへ再起動します。以前の"
     "イメージはブートメニューに残るので、戻すのはキー操作ひとつで、再インストール"
     "ではありません。",
     "Обновление скачивает целый новый образ и перезагружается в него. Предыдущий "
     "остаётся в меню загрузки, поэтому откат — это нажатие клавиши, а не "
     "переустановка.",
     "Оновлення завантажує цілий новий образ і перезавантажується в нього. "
     "Попередній лишається в меню завантаження, тож відкат — це натискання клавіші, "
     "а не перевстановлення."),
    ("Your files are not the system",
     "Os teus ficheiros não são o sistema",
     "Tus archivos no son el sistema",
     "自分のファイルはシステムではありません",
     "Ваши файлы — не система",
     "Ваші файли — не система"),
    ("/home is untouched by an update. Documents, settings and your own shell "
     "and theme files survive every image.",
     "A atualização não toca em /home. Documentos, definições e os teus ficheiros "
     "de shell e de tema sobrevivem a cada imagem.",
     "La actualización no toca /home. Los documentos, los ajustes y tus propios "
     "archivos de shell y de tema sobreviven a cada imagen.",
     "更新で /home は変更されません。ドキュメント、設定、自分のシェルとテーマの"
     "ファイルは、どのイメージでも残ります。",
     "Обновление не трогает /home. Документы, настройки и ваши файлы оболочки и "
     "темы переживают каждый образ.",
     "Оновлення не чіпає /home. Документи, налаштування та ваші файли оболонки й "
     "теми переживають кожен образ."),
    ("Apps come from Flatpak first",
     "As aplicações vêm primeiro do Flatpak",
     "Las aplicaciones vienen primero de Flatpak",
     "アプリはまず Flatpak から",
     "Приложения сначала из Flatpak",
     "Застосунки спершу з Flatpak"),
    ("Bazaar and Warehouse install Flatpaks: they update on their own, "
     "independent of the image. A Fedora package is layered on top only when no "
     "Flatpak exists, and it stays until you remove it.",
     "O Bazaar e o Warehouse instalam Flatpaks: atualizam-se sozinhos, "
     "independentemente da imagem. Um pacote Fedora só entra por cima quando não "
     "existe Flatpak, e fica até o removeres.",
     "Bazaar y Warehouse instalan Flatpaks: se actualizan solos, "
     "independientemente de la imagen. Un paquete de Fedora se añade encima solo "
     "cuando no existe Flatpak, y permanece hasta que lo quites.",
     "Bazaar と Warehouse が Flatpak をインストールします。イメージとは関係なく"
     "自動で更新されます。Flatpak がない場合だけ Fedora のパッケージを重ね、削除"
     "するまで残ります。",
     "Bazaar и Warehouse устанавливают Flatpak: они обновляются сами, независимо "
     "от образа. Пакет Fedora добавляется сверху только когда Flatpak нет, и "
     "остаётся, пока вы его не удалите.",
     "Bazaar і Warehouse встановлюють Flatpak: вони оновлюються самі, незалежно "
     "від образу. Пакунок Fedora додається зверху лише коли Flatpak немає, і "
     "лишається, доки ви його не видалите."),
    ("Nothing here needs a terminal",
     "Nada aqui precisa de terminal",
     "Nada de esto necesita una terminal",
     "ここでの操作に端末は要りません",
     "Здесь ничего не требует терминала",
     "Тут нічого не потребує термінала"),
    ("Floatblue Appearance and the Control Centre run the same commands, so a "
     "GUI action and a command line one are identical.",
     "O Aspeto da Floatblue e o Centro de Controlo correm os mesmos comandos, "
     "por isso uma ação na interface e uma na linha de comandos são idênticas.",
     "Floatblue Apariencia y el Centro de control ejecutan los mismos comandos, "
     "así que una acción en la interfaz y una en la terminal son idénticas.",
     "Floatblue の外観とコントロールセンターは同じコマンドを実行するので、GUI の"
     "操作とコマンドラインの操作は同じ結果になります。",
     "«Внешний вид» Floatblue и Центр управления запускают одни и те же команды, "
     "поэтому действие в интерфейсе и в терминале одинаковы.",
     "«Вигляд» Floatblue і Центр керування запускають ті самі команди, тож дія в "
     "інтерфейсі й у терміналі однакові."),
    ("These apps arrive as Flatpaks. If the first login is already fetching "
     "them, this page follows along; if not, install them here and watch the "
     "progress.",
     "Estas aplicações chegam como Flatpaks. Se o primeiro início de sessão já as "
     "está a descarregar, esta página acompanha; se não, instala-as aqui e vê o "
     "progresso.",
     "Estas aplicaciones llegan como Flatpaks. Si el primer inicio de sesión ya "
     "las está descargando, esta página lo sigue; si no, instálalas aquí y mira el "
     "progreso.",
     "これらのアプリは Flatpak で入ります。最初のログインで取得中の場合はこのページ"
     "が追従します。そうでなければ、ここからインストールして進捗を確認できます。",
     "Эти приложения приходят как Flatpak. Если первый вход уже их скачивает, "
     "страница это отследит; если нет — установите их здесь и следите за "
     "прогрессом.",
     "Ці застосунки надходять як Flatpak. Якщо перший вхід уже їх завантажує, "
     "сторінка це відстежить; якщо ні — встановіть їх тут і стежте за поступом."),
    ("Another install is running",
     "Outra instalação está em curso",
     "Hay otra instalación en curso",
     "別のインストールが実行中です",
     "Идёт другая установка",
     "Триває інше встановлення"),
    ("The list updates on its own",
     "A lista atualiza-se sozinha",
     "La lista se actualiza sola",
     "リストは自動で更新されます",
     "Список обновляется сам",
     "Список оновлюється сам"),
    ("One of the eight Flat Remix accents the image ships, each with a light and "
     "a dark sheet. GTK apps change straight away; the panel and the login "
     "screen finish at your next login.",
     "Uma das oito cores de destaque do Flat Remix que a imagem traz, cada uma "
     "com folha clara e escura. As aplicações GTK mudam já; o painel e o ecrã de "
     "início de sessão só no próximo início de sessão.",
     "Uno de los ocho colores de acento de Flat Remix que incluye la imagen, cada "
     "uno con hoja clara y oscura. Las aplicaciones GTK cambian al momento; el "
     "panel y la pantalla de inicio de sesión terminan en tu próximo inicio.",
     "イメージに入っている 8 つの Flat Remix アクセントカラーのひとつで、それぞれ"
     "ライトとダークのシートがあります。GTK アプリはすぐに変わり、パネルとログイン"
     "画面は次のログインで切り替わります。",
     "Один из восьми акцентных цветов Flat Remix в образе, каждый со светлой и "
     "тёмной темой. Приложения GTK меняются сразу; панель и экран входа — при "
     "следующем входе.",
     "Один із восьми акцентних кольорів Flat Remix в образі, кожен зі світлою й "
     "темною темою. Застосунки GTK змінюються одразу; панель та екран входу — під "
     "час наступного входу."),
    ("Mode", "Modo", "Modo", "モード", "Режим", "Режим"),
    ("Accent", "Cor de destaque", "Color de acento", "アクセントカラー",
     "Акцентный цвет", "Акцентний колір"),
    ("Accent: {value}", "Cor de destaque: {value}", "Color de acento: {value}",
     "アクセントカラー: {value}", "Акцентный цвет: {value}",
     "Акцентний колір: {value}"),
    ("Mode: {value}", "Modo: {value}", "Modo: {value}", "モード: {value}",
     "Режим: {value}", "Режим: {value}"),
    ("What the highlight, the dock and the panel are drawn in",
     "A cor do destaque, da dock e do painel",
     "El color del resalte, del dock y del panel",
     "ハイライト、ドック、パネルの色",
     "Цвет выделения, дока и панели",
     "Колір виділення, дока та панелі"),
    ("Follow the system", "Seguir o sistema", "Seguir el sistema",
     "システムに合わせる", "Как в системе", "Як у системі"),
    ("Dark", "Escuro", "Oscuro", "ダーク", "Тёмный", "Темний"),
    ("Light", "Claro", "Claro", "ライト", "Светлый", "Світлий"),
    ("Blue", "Azul", "Azul", "青", "Синий", "Синій"),
    ("Cyan", "Ciano", "Cian", "シアン", "Голубой", "Блакитний"),
    ("Green", "Verde", "Verde", "緑", "Зелёный", "Зелений"),
    ("Orange", "Laranja", "Naranja", "オレンジ", "Оранжевый", "Оранжевий"),
    ("Red", "Vermelho", "Rojo", "赤", "Красный", "Червоний"),
    ("Teal", "Verde-azulado", "Verde azulado", "ティール", "Бирюзовый",
     "Бірюзовий"),
    ("Violet", "Violeta", "Violeta", "バイオレット", "Фиолетовый", "Фіолетовий"),
    ("Yellow", "Amarelo", "Amarillo", "黄", "Жёлтый", "Жовтий"),
    ("Pick the shape you already know. The dock changes now. Dash to Panel and "
     "Tiling Assistant ship turned off, and only the shape that needs one "
     "switches it on.",
     "Escolhe a forma que já conheces. A dock muda já. O Dash to Panel e o "
     "Tiling Assistant vêm desligados, e só a forma que precisa liga o seu.",
     "Elige la forma que ya conoces. El dock cambia ahora. Dash to Panel y Tiling "
     "Assistant vienen desactivados, y solo la forma que lo necesita activa el "
     "suyo.",
     "見なれた形を選んでください。ドックはすぐに変わります。Dash to Panel と "
     "Tiling Assistant は切ってあり、必要な形だけが有効にします。",
     "Выберите привычную форму. Док меняется сразу. Dash to Panel и Tiling "
     "Assistant выключены, и только нужная форма включает свой.",
     "Оберіть звичну форму. Док змінюється одразу. Dash to Panel і Tiling "
     "Assistant вимкнені, і лише потрібна форма вмикає свій."),
    ("A compact dock that hides itself; buttons on the right",
     "Uma dock compacta que se esconde; botões à direita",
     "Un dock compacto que se oculta; botones a la derecha",
     "自動で隠れるコンパクトなドック。ボタンは右側",
     "Компактный док, который прячется; кнопки справа",
     "Компактний док, що ховається; кнопки праворуч"),
    ("Dock always visible along the bottom; buttons on the left",
     "Dock sempre visível em baixo; botões à esquerda",
     "Dock siempre visible abajo; botones a la izquierda",
     "下部に常に表示されるドック。ボタンは左側",
     "Док всегда виден внизу; кнопки слева",
     "Док завжди видимий унизу; кнопки ліворуч"),
    ("A full-width taskbar that stays visible (Dash to Panel)",
     "Uma barra de tarefas de largura total sempre visível (Dash to Panel)",
     "Una barra de tareas de ancho completo siempre visible (Dash to Panel)",
     "幅いっぱいで常に表示されるタスクバー（Dash to Panel）",
     "Панель задач на всю ширину, всегда видимая (Dash to Panel)",
     "Панель завдань на всю ширину, завжди видима (Dash to Panel)"),
    ("Edge tiling and snap layouts (Tiling Assistant)",
     "Ladrilhamento nas margens e layouts de encaixe (Tiling Assistant)",
     "Mosaico en los bordes y diseños de ajuste (Tiling Assistant)",
     "端でのタイル配置とスナップレイアウト（Tiling Assistant）",
     "Тайлинг от краёв и раскладки прикрепления (Tiling Assistant)",
     "Тайлінг від країв і розкладки прикріплення (Tiling Assistant)"),
    ("A tall floating dock, no window buttons",
     "Uma dock flutuante alta, sem botões de janela",
     "Un dock flotante alto, sin botones de ventana",
     "縦長のフローティングドック。ウィンドウボタンなし",
     "Высокий плавающий док без кнопок окна",
     "Високий плаваючий док без кнопок вікна"),
    ("Tiling", "Ladrilhamento", "Mosaico", "タイル", "Тайлинг", "Тайлінг"),
    ("The layout did not apply", "O layout não foi aplicado",
     "El diseño no se aplicó", "レイアウトを適用できませんでした",
     "Раскладка не применилась", "Розкладку не застосовано"),
    ("the layout did not apply", "o layout não foi aplicado",
     "el diseño no se aplicó", "レイアウトを適用できませんでした",
     "раскладка не применилась", "розкладку не застосовано"),
    ("Animations are the first thing to go on older hardware.",
     "As animações são a primeira coisa a cortar em hardware antigo.",
     "Las animaciones son lo primero que se quita en hardware antiguo.",
     "古いハードウェアでは、まずアニメーションを切ります。",
     "На старом оборудовании первым делом отключают анимации.",
     "На старому обладнанні першим ділом вимикають анімації."),
    ("Performance mode", "Modo de desempenho", "Modo de rendimiento",
     "パフォーマンスモード", "Режим производительности",
     "Режим продуктивності"),
    ("Disables GNOME and dock animations",
     "Desativa as animações do GNOME e da dock",
     "Desactiva las animaciones de GNOME y del dock",
     "GNOME とドックのアニメーションを無効にします",
     "Отключает анимации GNOME и дока",
     "Вимикає анімації GNOME і дока"),
    ("This machine reports {memory:.1f} GB of memory, so turning this on is "
     "worth it",
     "Esta máquina tem {memory:.1f} GB de memória, por isso vale a pena ativar "
     "isto",
     "Esta máquina tiene {memory:.1f} GB de memoria, así que merece la pena "
     "activarlo",
     "このマシンは {memory:.1f} GB のメモリなので、オンにする価値があります",
     "На этой машине {memory:.1f} ГБ памяти, поэтому включить стоит",
     "На цій машині {memory:.1f} ГБ пам'яті, тому ввімкнути варто"),
    ("Performance mode on", "Modo de desempenho ligado",
     "Modo de rendimiento activado", "パフォーマンスモードをオンにしました",
     "Режим производительности включён",
     "Режим продуктивності увімкнено"),
    ("Animations on", "Animações ligadas", "Animaciones activadas",
     "アニメーションをオンにしました", "Анимации включены",
     "Анімації увімкнено"),
    ("You can change this later", "Podes mudar isto depois",
     "Puedes cambiarlo más tarde", "あとで変更できます",
     "Это можно изменить позже", "Це можна змінити пізніше"),
    ("Appearance and the Control Centre both have the switch, and `floatblue "
     "performance off` undoes it.",
     "O Aspeto e o Centro de Controlo têm o mesmo interruptor, e `floatblue "
     "performance off` desfá-lo.",
     "Apariencia y el Centro de control tienen el mismo interruptor, y "
     "`floatblue performance off` lo deshace.",
     "外観とコントロールセンターにも同じスイッチがあり、`floatblue performance "
     "off` で元に戻せます。",
     "В разделе «Внешний вид» и в Центре управления есть тот же переключатель, а "
     "`floatblue performance off` его отменяет.",
     "У розділі «Вигляд» і в Центрі керування є той самий перемикач, а `floatblue "
     "performance off` його скасовує."),
    ("These are what make Floatblue look and behave like Floatblue. Turn off "
     "anything you do not want.",
     "São estas que fazem a Floatblue parecer e comportar-se como a Floatblue. "
     "Desliga o que não quiseres.",
     "Son las que hacen que Floatblue se vea y se comporte como Floatblue. "
     "Desactiva lo que no quieras.",
     "Floatblue らしい見た目と動きを作っている拡張です。不要なものは切ってください。",
     "Именно они делают Floatblue похожей на Floatblue. Отключите всё, что не "
     "нужно.",
     "Саме вони роблять Floatblue схожою на Floatblue. Вимкніть усе, що не "
     "потрібно."),
    ("Loads the Flat Remix shell stylesheet",
     "Carrega a folha de estilo Flat Remix da shell",
     "Carga la hoja de estilo Flat Remix del shell",
     "Flat Remix のシェル用スタイルシートを読み込みます",
     "Загружает таблицу стилей оболочки Flat Remix",
     "Завантажує таблицю стилів оболонки Flat Remix"),
    ("The bottom dock", "A dock inferior", "El dock inferior", "下部のドック",
     "Нижний док", "Нижній док"),
    ("Tray icons for modern apps", "Ícones de bandeja para aplicações modernas",
     "Iconos de bandeja para aplicaciones modernas", "最近のアプリのトレイアイコン",
     "Значки лотка для современных приложений",
     "Значки лотка для сучасних застосунків"),
    ("Keep the screen awake on request",
     "Manter o ecrã acordado a pedido",
     "Mantener la pantalla despierta cuando lo pidas",
     "要求に応じて画面を起こしておく",
     "Не давать экрану гаснуть по запросу",
     "Не давати екрану гаснути на вимогу"),
    ("Adjust shell elements", "Ajustar elementos da shell",
     "Ajustar elementos del shell", "シェルの要素を調整",
     "Настройка элементов оболочки", "Налаштування елементів оболонки"),
    ("gnome-extensions is missing on this system",
     "falta o gnome-extensions neste sistema",
     "falta gnome-extensions en este sistema",
     "このシステムには gnome-extensions がありません",
     "на этой системе нет gnome-extensions",
     "на цій системі немає gnome-extensions"),
    ("That did not work", "Isso não funcionou", "Eso no funcionó",
     "うまくいきませんでした", "Это не сработало", "Це не спрацювало"),
    ("That is the setup", "A configuração está feita", "La configuración está "
     "hecha", "設定は完了です", "Настройка завершена", "Налаштування завершено"),
    ("Everything you chose is applied. Nothing here is permanent.",
     "Tudo o que escolheste está aplicado. Nada aqui é permanente.",
     "Todo lo que elegiste está aplicado. Nada de esto es permanente.",
     "選んだ内容はすべて適用されました。ここでの設定はどれも一時的なものです。",
     "Всё, что вы выбрали, применено. Ничто из этого не навсегда.",
     "Усе, що ви обрали, застосовано. Ніщо з цього не назавжди."),
    ("Where to go next", "Para onde ir a seguir", "Adónde ir ahora",
     "次にやること", "Куда дальше", "Куди далі"),
    ("The Control Centre has updates, rollback, the firewall, Android apps and "
     "the offline guide.",
     "O Centro de Controlo tem atualizações, reversão, a firewall, aplicações "
     "Android e o guia offline.",
     "El Centro de control tiene actualizaciones, reversión, el cortafuegos, "
     "aplicaciones Android y la guía sin conexión.",
     "コントロールセンターには更新、ロールバック、ファイアウォール、Android アプリ、"
     "オフラインガイドがあります。",
     "В Центре управления есть обновления, откат, межсетевой экран, приложения "
     "Android и офлайн-руководство.",
     "У Центрі керування є оновлення, відкат, міжмережевий екран, застосунки "
     "Android і офлайн-посібник."),
    ("Open the Floatblue Control Centre", "Abrir o Centro de Controlo da "
     "Floatblue", "Abrir el Centro de control de Floatblue",
     "Floatblue コントロールセンターを開く",
     "Открыть Центр управления Floatblue",
     "Відкрити Центр керування Floatblue"),
    ("Open Floatblue Appearance", "Abrir o Aspeto da Floatblue",
     "Abrir Floatblue Apariencia", "Floatblue の外観を開く",
     "Открыть «Внешний вид» Floatblue", "Відкрити «Вигляд» Floatblue"),
    ("Log out now?", "Terminar sessão agora?", "¿Cerrar la sesión ahora?",
     "今すぐログアウトしますか？", "Выйти из сеанса сейчас?",
     "Вийти із сеансу зараз?"),
    ("Save your work first. The new colours and layout appear when you sign "
     "back in.",
     "Guarda o teu trabalho primeiro. As novas cores e o layout aparecem quando "
     "voltares a iniciar sessão.",
     "Guarda tu trabajo primero. Los nuevos colores y el diseño aparecen al "
     "volver a iniciar sesión.",
     "先に作業を保存してください。新しい色とレイアウトは、再ログインすると反映されます。",
     "Сначала сохраните работу. Новые цвета и раскладка появятся после повторного "
     "входа.",
     "Спершу збережіть роботу. Нові кольори й розкладка з'являться після "
     "повторного входу."),
    ("Cancel", "Cancelar", "Cancelar", "キャンセル", "Отмена", "Скасувати"),
    ("Log out once to finish: {reason}",
     "Termina sessão uma vez para concluir: {reason}",
     "Cierra la sesión una vez para terminar: {reason}",
     "終えるには一度ログアウトしてください: {reason}",
     "Выйдите из сеанса один раз, чтобы завершить: {reason}",
     "Вийдіть із сеансу один раз, щоб завершити: {reason}"),
)

# Names of things, not words to translate.
_IDENTITY = ("GNOME", "macOS", "Windows", "Android")

STRINGS: dict[str, dict[str, str]] = {code: {} for code in LANGUAGES}
for _row in ROWS:
    for _index, _code in enumerate(LANGUAGES, start=1):
        STRINGS[_code][_row[0]] = _row[_index]

for _name in _IDENTITY:
    for _code in LANGUAGES:
        STRINGS[_code][_name] = _name
