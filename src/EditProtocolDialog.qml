import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: rootDialog
    title: qsTr("Edit Protocol")
    modal: true
    anchors.centerIn: parent
    standardButtons: Dialog.Ok | Dialog.Cancel

    property var targetIndex: null
    property string initialName: ""
    property string initialUser: ""
    property string initialPassword: ""

    contentItem: ColumnLayout {
        spacing: 8

        Label {
            text: qsTr("Protocol name:")
        }

        ComboBox {
            id: nameCombo
            model: ["MQTT", "TCP"]
        }

        Label {
            text: qsTr("User:")
        }

        TextField {
            id: userInput
            Layout.fillWidth: true
            selectByMouse: true
            onAccepted: rootDialog.accept()
        }

        Label {
            text: qsTr("Password:")
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            TextField {
                id: passwordInput
                Layout.fillWidth: true
                echoMode: showPasswordButton.checked ? TextInput.Normal : TextInput.Password
                selectByMouse: true
                onAccepted: rootDialog.accept()
            }

            ToolButton {
                id: showPasswordButton
                checkable: true
                text: checked ? qsTr("Hide") : qsTr("Show")
            }
        }
    }

    onOpened: {
        showPasswordButton.checked = false
        const idx = nameCombo.find(initialName)
        nameCombo.currentIndex = idx >= 0 ? idx : 0
    }

    onAccepted: {
        const cleanName = nameCombo.currentText.trim()
        const cleanUser = userInput.text.trim()
        const cleanPassword = passwordInput.text.trim()

        if (targetIndex && targetIndex.valid) {
            projectTreeModel.updateNodeAtIndex(targetIndex,
                                               cleanName,
                                               "",
                                               cleanUser,
                                               cleanPassword,
                                               "",
                                               "")
        }
    }
}
