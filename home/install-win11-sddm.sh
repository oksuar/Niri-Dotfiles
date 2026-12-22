#!/usr/bin/env bash
set -euo pipefail

THEME_NAME="win11"
THEME_DIR="/usr/share/sddm/themes/${THEME_NAME}"
CONF_DIR="/etc/sddm.conf.d"
CONF_FILE="${CONF_DIR}/10-win11-theme.conf"

usage() {
  cat <<EOF
Usage: sudo $0 [OPTIONS]

Install a Windows 11-inspired SDDM login theme.

Options:
  --uninstall   Remove the theme and its SDDM configuration
  --preview     Preview the theme in test mode (requires sddm-greeter)
  -h, --help    Show this help message
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ "${1:-}" == "--preview" ]]; then
  if ! command -v sddm-greeter >/dev/null 2>&1; then
    echo "Error: sddm-greeter not found." >&2
    exit 1
  fi
  if [[ ! -d "$THEME_DIR" ]]; then
    echo "Error: Theme not installed at $THEME_DIR. Run with sudo first." >&2
    exit 1
  fi
  exec sddm-greeter --test-mode --theme "$THEME_DIR"
fi

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root (e.g., sudo $0)" >&2
  exit 1
fi

if [[ "${1:-}" == "--uninstall" ]]; then
  rm -rf "$THEME_DIR"
  rm -f "$CONF_FILE"
  echo "Uninstalled ${THEME_NAME} SDDM theme."
  exit 0
fi

echo "Installing Windows 11 SDDM theme to ${THEME_DIR}..."
mkdir -p "$THEME_DIR" "$CONF_DIR"

cat > "${THEME_DIR}/metadata.desktop" <<'EOF'
[SddmGreeterTheme]
Name=Windows 11
Description=Windows 11 inspired SDDM login theme
Author=Custom Script
License=MIT
Type=sddm-theme
Version=1.0
MainScript=Main.qml
ConfigFile=theme.conf
TranslationsDirectory=translations
Theme-Id=win11
Theme-API=2.0
EOF

cat > "${THEME_DIR}/theme.conf" <<'EOF'
[General]
# Leave Background empty for the built-in Windows 11 bloom gradient,
# or set a path to a custom wallpaper image.
Background=
AccentColor=#0078D4
FontFamily=Segoe UI, Noto Sans, Sans-Serif
EOF

cat > "${THEME_DIR}/Main.qml" <<'EOF'
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0b192c"

    property string accentColor: config.AccentColor || "#0078D4"
    property string fontFamily: config.FontFamily || "Noto Sans"
    property int currentUserIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int currentSessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorMessage: ""

    // Built-in Windows 11-style abstract bloom background
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#091526" }
            GradientStop { position: 0.5; color: "#0f2847" }
            GradientStop { position: 1.0; color: "#07101d" }
        }
    }

    // Soft glowing bloom shapes
    Rectangle {
        width: parent.width * 0.55
        height: width
        radius: width / 2
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -parent.width * 0.08
        anchors.verticalCenterOffset: -parent.height * 0.05
        opacity: 0.35
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#1a73e8" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    Rectangle {
        width: parent.width * 0.42
        height: width
        radius: width / 2
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: parent.width * 0.12
        anchors.verticalCenterOffset: parent.height * 0.10
        opacity: 0.25
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#00b4d8" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Optional custom wallpaper
    Image {
        anchors.fill: parent
        source: config.Background ? config.Background : ""
        fillMode: Image.PreserveAspectCrop
        visible: config.Background !== undefined && config.Background !== ""
    }

    // Subtle dark scrim for legibility
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.22
    }

    // Top-right clock & date
    Column {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 36
        anchors.rightMargin: 48
        spacing: 2

        Text {
            id: clockText
            anchors.right: parent.right
            color: "#ffffff"
            font.family: root.fontFamily
            font.pixelSize: 44
            font.weight: Font.Light
            text: Qt.formatTime(new Date(), "hh:mm")
        }

        Text {
            id: dateText
            anchors.right: parent.right
            color: "#d0d7de"
            font.family: root.fontFamily
            font.pixelSize: 15
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                var now = new Date()
                clockText.text = Qt.formatTime(now, "hh:mm")
                dateText.text = Qt.formatDate(now, "dddd, MMMM d")
            }
        }
    }

    // Center login card
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 18
        width: 320

        // User avatar
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            width: 112
            height: 112
            radius: 56
            color: "#2a3b52"
            border.color: "#40ffffff"
            border.width: 2

            Text {
                anchors.centerIn: parent
                text: {
                    var name = userModel.data(userModel.index(root.currentUserIndex, 0), Qt.DisplayRole) || "U"
                    return name.charAt(0).toUpperCase()
                }
                color: "#ffffff"
                font.family: root.fontFamily
                font.pixelSize: 44
                font.weight: Font.DemiBold
            }
        }

        // Username + cycle button if multiple users
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8

            Text {
                text: userModel.data(userModel.index(root.currentUserIndex, 0), Qt.DisplayRole) || "User"
                color: "#ffffff"
                font.family: root.fontFamily
                font.pixelSize: 24
                font.weight: Font.Medium
            }

            Button {
                visible: userModel.rowCount() > 1
                text: "⇄"
                flat: true
                contentItem: Text {
                    text: parent.text
                    color: "#cbd5e1"
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 12
                    color: parent.hovered ? "#25ffffff" : "transparent"
                }
                onClicked: {
                    root.currentUserIndex = (root.currentUserIndex + 1) % userModel.rowCount()
                    root.errorMessage = ""
                    passwordField.forceActiveFocus()
                }
            }
        }

        // Windows 11 acrylic-style password box
        Rectangle {
            Layout.fillWidth: true
            height: 44
            radius: 8
            color: "#cc1f242d"
            border.color: passwordField.activeFocus ? root.accentColor : "#33ffffff"
            border.width: passwordField.activeFocus ? 2 : 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 6
                spacing: 6

                TextInput {
                    id: passwordField
                    Layout.fillWidth: true
                    echoMode: TextInput.Password
                    color: "#ffffff"
                    font.family: root.fontFamily
                    font.pixelSize: 15
                    verticalAlignment: TextInput.AlignVCenter
                    focus: true
                    selectByMouse: true

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Password"
                        color: "#8b949e"
                        font.family: root.fontFamily
                        font.pixelSize: 14
                        visible: !passwordField.text && !passwordField.activeFocus
                    }

                    Keys.onReturnPressed: attemptLogin()
                    Keys.onEnterPressed: attemptLogin()
                }

                Button {
                    width: 32
                    height: 32
                    text: "→"
                    contentItem: Text {
                        text: parent.text
                        color: "#ffffff"
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: parent.pressed ? "#005a9e" : (parent.hovered ? root.accentColor : "#25ffffff")
                    }
                    onClicked: attemptLogin()
                }
            }
        }

        // Error message
        Text {
            Layout.alignment: Qt.AlignHCenter
            visible: root.errorMessage !== ""
            text: root.errorMessage
            color: "#ff7b72"
            font.family: root.fontFamily
            font.pixelSize: 13
        }
    }

    // Bottom-left session selector
    Button {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 32
        anchors.bottomMargin: 28
        height: 34
        padding: 12

        text: "Session: " + (sessionModel.data(sessionModel.index(root.currentSessionIndex, 0), Qt.DisplayRole) || "Default")
        contentItem: Text {
            text: parent.text
            color: "#e6edf3"
            font.family: root.fontFamily
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 6
            color: parent.hovered ? "#30ffffff" : "#18ffffff"
            border.color: "#22ffffff"
        }
        onClicked: {
            if (sessionModel.rowCount() > 0) {
                root.currentSessionIndex = (root.currentSessionIndex + 1) % sessionModel.rowCount()
            }
        }
    }

    // Bottom-right power controls
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 32
        anchors.bottomMargin: 28
        spacing: 10

        Repeater {
            model: [
                { label: "Sleep", action: "suspend" },
                { label: "Restart", action: "reboot" },
                { label: "Shut down", action: "poweroff" }
            ]
            delegate: Button {
                height: 34
                padding: 12
                text: modelData.label
                contentItem: Text {
                    text: parent.text
                    color: "#e6edf3"
                    font.family: root.fontFamily
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 6
                    color: parent.hovered ? "#30ffffff" : "#18ffffff"
                    border.color: "#22ffffff"
                }
                onClicked: {
                    if (modelData.action === "suspend") sddm.suspend()
                    else if (modelData.action === "reboot") sddm.reboot()
                    else if (modelData.action === "poweroff") sddm.powerOff()
                }
            }
        }
    }

    function attemptLogin() {
        var user = userModel.data(userModel.index(root.currentUserIndex, 0), Qt.DisplayRole)
        sddm.login(user, passwordField.text, root.currentSessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorMessage = "The password is incorrect. Try again."
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
    }
}
EOF

cat > "$CONF_FILE" <<EOF
[Theme]
Current=${THEME_NAME}
EOF

echo "Done! Installed '${THEME_NAME}' theme and configured ${CONF_FILE}."
echo "You can preview it with: $0 --preview"
