// WorkDesk: уведомление о новом ID (утверждено владельцем 28.12.2026, карточка q-wd-new-id-106).
// Служба после отказа сервера адресов по uuid (handle_uuid_mismatch) берёт новый ID и записывает отметку
// «ID|время» в свои настройки (WorkDesk2.toml), она переживает перезапуск. Окно программы получает её по IPC,
// сутки показывает строку под ID и один раз на пользователя - системное уведомление. Повторно ID меняется - в
// отметке последний.
#[allow(unused_imports)]
use hbb_common::config::{Config, LocalConfig};

pub const OPTION: &str = "workdesk-new-id";
const SHOWN: &str = "workdesk-new-id-shown";
const DAY: u64 = 24 * 60 * 60;
const CLOCK_SKEW: u64 = 5 * 60;

fn now() -> u64 {
    std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0)
}

/// Служба: вызывается только из handle_uuid_mismatch и только если прежний ID был и отличается.
pub fn record(old_id: &str, new_id: &str) {
    if old_id.is_empty() || new_id.is_empty() || old_id == new_id {
        return;
    }
    hbb_common::log::info!("ID changed after UUID_MISMATCH, new-ID notice recorded");
    Config::set_option(OPTION.to_owned(), format!("{}|{}", new_id, now()));
}

fn parse(v: &str) -> Option<(&str, u64)> {
    let (id, ts) = v.split_once('|')?;
    Some((id, ts.parse().ok()?))
}

/// Отметка действует: ID совпадает с текущим и сутки не прошли.
pub fn active(v: &str, current_id: &str, now: u64) -> Option<String> {
    let (id, ts) = parse(v)?;
    if id.is_empty() || id != current_id || ts > now + CLOCK_SKEW || now.saturating_sub(ts) >= DAY {
        return None;
    }
    Some(id.to_owned())
}

/// Окно программы (процесс пользователя): текст строки под ID или пусто. Системное уведомление - один раз на
/// пользователя для каждой отметки (флаг в его локальных настройках).
#[cfg(not(any(target_os = "android", target_os = "ios")))]
pub fn notice() -> String {
    let v = crate::ipc::get_options().get(OPTION).cloned().unwrap_or_default();
    if v.is_empty() {
        return String::new();
    }
    let Some(id) = active(&v, &crate::ipc::get_id(), now()) else {
        return String::new();
    };
    let text = crate::lang::translate("workdesk-new-id-text".to_owned()).replace("{}", &id);
    if LocalConfig::get_option(SHOWN) != v {
        LocalConfig::set_option(SHOWN.to_owned(), v.clone());
        show_system(&crate::lang::translate("workdesk-new-id-title".to_owned()), &text);
    }
    text
}

#[cfg(any(target_os = "android", target_os = "ios"))]
pub fn notice() -> String {
    String::new()
}

/// Windows: своё имя отправителя уведомления (AppUserModelID), иначе тост приходит от «Windows PowerShell».
/// Ключ в ветке пользователя (окно программы работает от его имени); удаление программы убирает его у того,
/// кто удаляет (get_before_uninstall), у остальных пользователей остаётся одна строка с именем «WorkDesk».
#[cfg(target_os = "windows")]
pub const AUMID: &str = "kz.workdesk.WorkDesk";

#[cfg(target_os = "windows")]
pub fn register_aumid() -> bool {
    use winreg::{enums::HKEY_CURRENT_USER, RegKey};
    let hkcu = RegKey::predef(HKEY_CURRENT_USER);
    let Ok((key, _)) = hkcu.create_subkey(format!("Software\\Classes\\AppUserModelId\\{}", AUMID)) else {
        return false;
    };
    if key.set_value("DisplayName", &"WorkDesk").is_err() {
        return false;
    }
    if let Some(dir) = std::env::current_exe().ok().and_then(|e| e.parent().map(|d| d.to_path_buf())) {
        let ico = dir.join("data").join("flutter_assets").join("assets").join("icon.ico");
        if ico.exists() {
            key.set_value("IconUri", &ico.to_string_lossy().to_string()).ok();
        }
    }
    true
}

/// Имя отправителя для тостов установки и обновления (core_main): своё, если ключ записан; иначе прежнее
/// POWERSHELL_APP_ID, чтобы человек всё равно увидел итог. Установка идёт от администратора, поэтому ключ
/// ложится в HKCU того, от чьего имени идёт процесс: там же Windows его и ищет для этого тоста.
#[cfg(target_os = "windows")]
pub fn toast_app_id() -> &'static str {
    if register_aumid() {
        AUMID
    } else {
        tauri_winrt_notification::Toast::POWERSHELL_APP_ID
    }
}

#[cfg(target_os = "windows")]
fn show_system(title: &str, text: &str) {
    use tauri_winrt_notification::{Duration, Sound, Toast};
    // Не удалось записать своё имя - уведомление не показываем, остаётся строка в окне
    if !register_aumid() {
        hbb_common::log::warn!("AppUserModelId not registered, new-ID toast skipped");
        return;
    }
    Toast::new(AUMID)
        .title(title)
        .text1(text)
        .sound(Some(Sound::Default))
        .duration(Duration::Long)
        .show()
        .ok();
}

#[cfg(target_os = "linux")]
fn show_system(title: &str, text: &str) {
    // Без оболочки, аргументы списком. Нет notify-send - остаётся строка в окне.
    if let Ok(mut c) = std::process::Command::new("notify-send")
        .arg("--app-name=WorkDesk")
        .arg(title)
        .arg(text)
        .spawn()
    {
        std::thread::spawn(move || {
            c.wait().ok();
        });
    }
}

// macOS: системное уведомление через osascript приходит от «Редактора скриптов», а своё (UNUserNotificationCenter)
// требует подписи Apple и разрешения человека. Поэтому на Mac - одно сообщение в главном окне WorkDesk: окно
// забирает его через popup() (тот же процесс), повторно не показывается - флаг SHOWN выше.
#[cfg(target_os = "macos")]
static POPUP: std::sync::Mutex<Option<(String, String)>> = std::sync::Mutex::new(None);

#[cfg(target_os = "macos")]
fn show_system(title: &str, text: &str) {
    if let Ok(mut p) = POPUP.lock() {
        *p = Some((title.to_owned(), text.to_owned()));
    }
}

/// Окно программы: заголовок и текст сообщения один раз («заголовок\nтекст»), иначе пусто.
#[cfg(target_os = "macos")]
pub fn popup() -> String {
    POPUP
        .lock()
        .ok()
        .and_then(|mut p| p.take())
        .map(|(t, x)| format!("{}\n{}", t, x))
        .unwrap_or_default()
}

#[cfg(not(target_os = "macos"))]
pub fn popup() -> String {
    String::new()
}

#[cfg(not(any(target_os = "windows", target_os = "linux", target_os = "macos")))]
#[allow(dead_code)]
fn show_system(_title: &str, _text: &str) {}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn active_within_day_and_same_id() {
        assert_eq!(active("123|1000", "123", 1000 + DAY - 1), Some("123".to_owned()));
        assert_eq!(active("123|1000", "123", 1000 + DAY), None);
        assert_eq!(active("123|1000", "456", 1001), None);
        assert_eq!(active("123|9999999", "123", 1000), None);
        assert_eq!(active("garbage", "123", 1000), None);
        assert_eq!(active("|1000", "", 1000), None);
    }
}
