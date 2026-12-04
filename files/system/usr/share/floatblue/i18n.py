"""Translations for the Floatblue apps.

GNU gettext would mean .po sources, a compile step and a build dependency for
what is a few dozen short labels, so the catalogue is a plain dict keyed by the
English text. A missing key falls back to English, which keeps a half
translated app usable instead of showing empty labels.

The apps put this directory on sys.path and import ``_``; nothing is installed
into site-packages.
"""

from __future__ import annotations

import os

SUPPORTED = ("pt_BR", "es", "ja", "ru", "uk")

CATALOG: dict[str, dict[str, str]] = {
    "pt_BR": {
        "Floatblue Setup": "Configuração da Floatblue",
        "About two minutes": "Cerca de dois minutos",
        "Skip": "Saltar",
        "Back": "Voltar",
        "Continue": "Continuar",
        "Finish": "Concluir",
        "Log out": "Terminar sessão",
        "Step {current} of {total}": "Passo {current} de {total}",
        "Welcome to Floatblue": "Bem-vindo à Floatblue",
        "How this system works": "Como este sistema funciona",
        "Colours": "Cores",
        "Speed": "Velocidade",
        "Extensions": "Extensões",
        "Apps": "Aplicações",
        "That is the setup": "A configuração está feita",
        "The Flatpak selection": "A seleção de Flatpaks",
        "Installed": "Instalado",
        "Installing…": "A instalar…",
        "Not installed": "Não instalado",
        "Install the missing ones": "Instalar as que faltam",
        "Check again": "Verificar novamente",
        "Installation in progress": "Instalação em curso",
        "Another install is running": "Outra instalação está em curso",
        "Done — everything is installed": "Concluído — está tudo instalado",
        "Could not start the installation": "Não foi possível iniciar a instalação",
        "Calculator": "Calculadora",
        "Clocks": "Relógios",
        "Notes": "Notas",
        "Web Apps": "Aplicações web",
        "History": "Histórico",
        "Convert": "Converter",
        "Units": "Unidades",
        "Clear": "Limpar",
        "Copy": "Copiar",
        "World clocks": "Relógios do mundo",
        "Timer": "Temporizador",
        "Stopwatch": "Cronómetro",
        "Start": "Iniciar",
        "Pause": "Pausar",
        "Reset": "Reiniciar",
        "Laps": "Voltas",
        "New note": "Nova nota",
        "Search": "Procurar",
        "Preview": "Pré-visualizar",
        "Delete": "Eliminar",
        "Add a web app": "Adicionar uma aplicação web",
        "Name": "Nome",
        "Address": "Endereço",
        "Create": "Criar",
    },
    "es": {
        "Floatblue Setup": "Configuración de Floatblue",
        "About two minutes": "Unos dos minutos",
        "Skip": "Omitir",
        "Back": "Atrás",
        "Continue": "Continuar",
        "Finish": "Finalizar",
        "Log out": "Cerrar sesión",
        "Step {current} of {total}": "Paso {current} de {total}",
        "Welcome to Floatblue": "Bienvenido a Floatblue",
        "How this system works": "Cómo funciona este sistema",
        "Colours": "Colores",
        "Speed": "Velocidad",
        "Extensions": "Extensiones",
        "Apps": "Aplicaciones",
        "That is the setup": "La configuración está lista",
        "The Flatpak selection": "La selección de Flatpaks",
        "Installed": "Instalado",
        "Installing…": "Instalando…",
        "Not installed": "No instalado",
        "Install the missing ones": "Instalar las que faltan",
        "Check again": "Comprobar de nuevo",
        "Installation in progress": "Instalación en curso",
        "Another install is running": "Hay otra instalación en curso",
        "Done — everything is installed": "Listo: todo está instalado",
        "Could not start the installation": "No se pudo iniciar la instalación",
        "Calculator": "Calculadora",
        "Clocks": "Relojes",
        "Notes": "Notas",
        "Web Apps": "Aplicaciones web",
        "History": "Historial",
        "Convert": "Convertir",
        "Units": "Unidades",
        "Clear": "Limpiar",
        "Copy": "Copiar",
        "World clocks": "Relojes del mundo",
        "Timer": "Temporizador",
        "Stopwatch": "Cronómetro",
        "Start": "Iniciar",
        "Pause": "Pausar",
        "Reset": "Reiniciar",
        "Laps": "Vueltas",
        "New note": "Nueva nota",
        "Search": "Buscar",
        "Preview": "Vista previa",
        "Delete": "Eliminar",
        "Add a web app": "Añadir una aplicación web",
        "Name": "Nombre",
        "Address": "Dirección",
        "Create": "Crear",
    },
    "ja": {
        "Floatblue Setup": "Floatblue のセットアップ",
        "About two minutes": "約2分",
        "Skip": "スキップ",
        "Back": "戻る",
        "Continue": "続ける",
        "Finish": "完了",
        "Log out": "ログアウト",
        "Step {current} of {total}": "ステップ {current} / {total}",
        "Welcome to Floatblue": "Floatblue へようこそ",
        "How this system works": "このシステムの仕組み",
        "Colours": "色",
        "Speed": "速度",
        "Extensions": "拡張機能",
        "Apps": "アプリ",
        "That is the setup": "セットアップ完了",
        "The Flatpak selection": "Flatpak の選択",
        "Installed": "インストール済み",
        "Installing…": "インストール中…",
        "Not installed": "未インストール",
        "Install the missing ones": "不足しているものをインストール",
        "Check again": "再確認",
        "Installation in progress": "インストール中",
        "Another install is running": "別のインストールが実行中です",
        "Done — everything is installed": "完了 — すべてインストール済みです",
        "Could not start the installation": "インストールを開始できませんでした",
        "Calculator": "電卓",
        "Clocks": "時計",
        "Notes": "ノート",
        "Web Apps": "ウェブアプリ",
        "History": "履歴",
        "Convert": "単位変換",
        "Units": "単位",
        "Clear": "消去",
        "Copy": "コピー",
        "World clocks": "世界時計",
        "Timer": "タイマー",
        "Stopwatch": "ストップウォッチ",
        "Start": "開始",
        "Pause": "一時停止",
        "Reset": "リセット",
        "Laps": "ラップ",
        "New note": "新しいノート",
        "Search": "検索",
        "Preview": "プレビュー",
        "Delete": "削除",
        "Add a web app": "ウェブアプリを追加",
        "Name": "名前",
        "Address": "アドレス",
        "Create": "作成",
    },
    "ru": {
        "Floatblue Setup": "Настройка Floatblue",
        "About two minutes": "Около двух минут",
        "Skip": "Пропустить",
        "Back": "Назад",
        "Continue": "Продолжить",
        "Finish": "Готово",
        "Log out": "Выйти",
        "Step {current} of {total}": "Шаг {current} из {total}",
        "Welcome to Floatblue": "Добро пожаловать в Floatblue",
        "How this system works": "Как устроена система",
        "Colours": "Цвета",
        "Speed": "Скорость",
        "Extensions": "Расширения",
        "Apps": "Приложения",
        "That is the setup": "Настройка завершена",
        "The Flatpak selection": "Набор Flatpak",
        "Installed": "Установлено",
        "Installing…": "Установка…",
        "Not installed": "Не установлено",
        "Install the missing ones": "Установить недостающие",
        "Check again": "Проверить снова",
        "Installation in progress": "Идёт установка",
        "Another install is running": "Уже идёт другая установка",
        "Done — everything is installed": "Готово — всё установлено",
        "Could not start the installation": "Не удалось начать установку",
        "Calculator": "Калькулятор",
        "Clocks": "Часы",
        "Notes": "Заметки",
        "Web Apps": "Веб-приложения",
        "History": "История",
        "Convert": "Перевод",
        "Units": "Единицы",
        "Clear": "Очистить",
        "Copy": "Копировать",
        "World clocks": "Мировые часы",
        "Timer": "Таймер",
        "Stopwatch": "Секундомер",
        "Start": "Старт",
        "Pause": "Пауза",
        "Reset": "Сброс",
        "Laps": "Круги",
        "New note": "Новая заметка",
        "Search": "Поиск",
        "Preview": "Просмотр",
        "Delete": "Удалить",
        "Add a web app": "Добавить веб-приложение",
        "Name": "Название",
        "Address": "Адрес",
        "Create": "Создать",
    },
    "uk": {
        "Floatblue Setup": "Налаштування Floatblue",
        "About two minutes": "Близько двох хвилин",
        "Skip": "Пропустити",
        "Back": "Назад",
        "Continue": "Продовжити",
        "Finish": "Готово",
        "Log out": "Вийти",
        "Step {current} of {total}": "Крок {current} з {total}",
        "Welcome to Floatblue": "Ласкаво просимо до Floatblue",
        "How this system works": "Як влаштована система",
        "Colours": "Кольори",
        "Speed": "Швидкість",
        "Extensions": "Розширення",
        "Apps": "Застосунки",
        "That is the setup": "Налаштування завершено",
        "The Flatpak selection": "Набір Flatpak",
        "Installed": "Встановлено",
        "Installing…": "Встановлення…",
        "Not installed": "Не встановлено",
        "Install the missing ones": "Встановити відсутні",
        "Check again": "Перевірити ще раз",
        "Installation in progress": "Триває встановлення",
        "Another install is running": "Уже триває інше встановлення",
        "Done — everything is installed": "Готово — усе встановлено",
        "Could not start the installation": "Не вдалося почати встановлення",
        "Calculator": "Калькулятор",
        "Clocks": "Годинники",
        "Notes": "Нотатки",
        "Web Apps": "Вебзастосунки",
        "History": "Історія",
        "Convert": "Перетворення",
        "Units": "Одиниці",
        "Clear": "Очистити",
        "Copy": "Копіювати",
        "World clocks": "Світові годинники",
        "Timer": "Таймер",
        "Stopwatch": "Секундомір",
        "Start": "Старт",
        "Pause": "Пауза",
        "Reset": "Скинути",
        "Laps": "Кола",
        "New note": "Нова нотатка",
        "Search": "Пошук",
        "Preview": "Перегляд",
        "Delete": "Видалити",
        "Add a web app": "Додати вебзастосунок",
        "Name": "Назва",
        "Address": "Адреса",
        "Create": "Створити",
    },
}


def _merge(*catalogs: dict[str, dict[str, str]]) -> None:
    """Fold the per-app catalogues into CATALOG, later files winning."""
    for catalog in catalogs:
        for code, strings in catalog.items():
            CATALOG.setdefault(code, {}).update(strings)


# Appearance, Control Centre and News carry their own files only because they
# are three apps worth of labels; the lookup stays one dict.
from i18n_extra import STRINGS as _extra  # noqa: E402
from i18n_extra_ru_uk import STRINGS as _extra_ru_uk  # noqa: E402
from i18n_extra_dialogs import STRINGS as _dialogs  # noqa: E402
from i18n_extra_dialogs_ru_uk import STRINGS as _dialogs_ru_uk  # noqa: E402
from i18n_extra_tour import STRINGS as _tour  # noqa: E402

_merge(_extra, _extra_ru_uk, _dialogs, _dialogs_ru_uk, _tour)


def language() -> str:
    """The first supported locale from LC_ALL, LC_MESSAGES or LANG."""
    for variable in ("LC_ALL", "LC_MESSAGES", "LANG"):
        value = os.environ.get(variable, "")
        if not value:
            continue
        code = value.split(".")[0].split("@")[0]
        if code in SUPPORTED:
            return code
        base = code.split("_")[0]
        for candidate in SUPPORTED:
            if candidate.split("_")[0] == base:
                return candidate
    return ""


def _(text: str) -> str:
    """Translate one label; unknown text is returned unchanged."""
    code = language()
    if not code:
        return text
    return CATALOG.get(code, {}).get(text, text)
