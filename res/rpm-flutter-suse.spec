Name:       workdesk
Version:    1.5.4
Release:    0
Summary:    RPM package
License:    AGPL-3.0
URL:        https://workdesk.kz
Vendor:     WorkDesk <info@worktime.kz>
Requires:   gtk3 libxcb1 libXfixes3 alsa-utils libXtst6 libva2 gstreamer-plugins-base gstreamer-plugin-pipewire
Recommends: libayatana-appindicator3-1 xdotool
Provides:   libdesktop_drop_plugin.so()(64bit), libdesktop_multi_window_plugin.so()(64bit), libfile_selector_linux_plugin.so()(64bit), libflutter_custom_cursor_plugin.so()(64bit), libflutter_linux_gtk.so()(64bit), libscreen_retriever_plugin.so()(64bit), libtray_manager_plugin.so()(64bit), liburl_launcher_linux_plugin.so()(64bit), libwindow_manager_plugin.so()(64bit), libwindow_size_plugin.so()(64bit), libtexture_rgba_renderer_plugin.so()(64bit)

# https://docs.fedoraproject.org/en-US/packaging-guidelines/Scriptlets/

%description
WorkDesk: remote desktop based on RustDesk (AGPL-3.0).

%prep
# we have no source, so nothing here

%build
# we have no source, so nothing here

# %global __python %{__python3}

%install

mkdir -p "%{buildroot}/usr/share/workdesk" && cp -r ${HBB}/flutter/build/linux/x64/release/bundle/* -t "%{buildroot}/usr/share/workdesk"
mkdir -p "%{buildroot}/usr/bin"
install -Dm 644 $HBB/res/workdesk.service -t "%{buildroot}/usr/share/workdesk/files"
install -Dm 644 $HBB/res/workdesk.desktop -t "%{buildroot}/usr/share/workdesk/files"
install -Dm 644 $HBB/res/workdesk-link.desktop -t "%{buildroot}/usr/share/workdesk/files"
install -Dm 644 $HBB/res/128x128@2x.png "%{buildroot}/usr/share/icons/hicolor/256x256/apps/workdesk.png"
install -Dm 644 $HBB/res/scalable.svg "%{buildroot}/usr/share/icons/hicolor/scalable/apps/workdesk.svg"

%files
/usr/share/workdesk/*
/usr/share/workdesk/files/workdesk.service
/usr/share/icons/hicolor/256x256/apps/workdesk.png
/usr/share/icons/hicolor/scalable/apps/workdesk.svg
/usr/share/workdesk/files/workdesk.desktop
/usr/share/workdesk/files/workdesk-link.desktop

%changelog
# let's skip this for now

%pre
# can do something for centos7
case "$1" in
  1)
    # for install
  ;;
  2)
    # for upgrade
    systemctl stop workdesk || true
  ;;
esac

%post
cp /usr/share/workdesk/files/workdesk.service /etc/systemd/system/workdesk.service
cp /usr/share/workdesk/files/workdesk.desktop /usr/share/applications/
cp /usr/share/workdesk/files/workdesk-link.desktop /usr/share/applications/
ln -sf /usr/share/workdesk/workdesk /usr/bin/workdesk
if command -v systemctl >/dev/null 2>&1; then systemctl daemon-reload || true; fi
if command -v systemctl >/dev/null 2>&1; then systemctl enable workdesk || true; fi
if command -v systemctl >/dev/null 2>&1; then systemctl start workdesk || true; fi
if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database || true; fi

%preun
case "$1" in
  0)
    # for uninstall
    if command -v systemctl >/dev/null 2>&1; then systemctl stop workdesk || true; fi
    if command -v systemctl >/dev/null 2>&1; then systemctl disable workdesk || true; fi
    rm /etc/systemd/system/workdesk.service || true
  ;;
  1)
    # for upgrade
  ;;
esac

%postun
case "$1" in
  0)
    # for uninstall
    rm /usr/bin/workdesk || true
    rmdir /usr/lib/workdesk || true
    rmdir /usr/local/workdesk || true
    rmdir /usr/share/workdesk || true
    rm /usr/share/applications/workdesk.desktop || true
    rm /usr/share/applications/workdesk-link.desktop || true
    if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database || true; fi
  ;;
  1)
    # for upgrade
    rmdir /usr/lib/workdesk || true
    rmdir /usr/local/workdesk || true
  ;;
esac
