import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: rootDialog
    title: qsTr("Edit Server")
    modal: true
    anchors.centerIn: parent
    standardButtons: Dialog.Ok | Dialog.Cancel

    property var targetIndex: null
    property string initialName: ""
    property string initialPassword: ""
    property string initialSsid: ""
    property string initialPort: ""

    contentItem: ColumnLayout {
        id: formLayout
        width: parent.width
        spacing: 8

        Label {
            text: qsTr("Server name:")
        }

        TextField {
            id: nameInput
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
                echoMode: TextInput.Password
                selectByMouse: true
                onAccepted: rootDialog.accept()
            }

            ToolButton {
                id: showPasswordButton
                checkable: true
                text: checked ? qsTr("Hide") : qsTr("Show")
            }
        }

        Label {
            text: qsTr("SSID:")
        }

        TextField {
            id: ssidInput
            Layout.fillWidth: true
            selectByMouse: true
            onAccepted: rootDialog.accept()
        }

        Label {
            text: qsTr("Port:")
        }

        TextField {
            id: portInput
            Layout.fillWidth: true
            placeholderText: qsTr("e.g. 1883 or 8080")
            validator: IntValidator {
                bottom: 1
                top: 65535
            }
            selectByMouse: true
            onAccepted: rootDialog.accept()
        }
    }

    onOpened: {
        showPasswordButton.checked = false
        nameInput.text = initialName
        passwordInput.text = initialPassword
        ssidInput.text = initialSsid
        portInput.text = initialPort
        nameInput.forceActiveFocus()
        nameInput.selectAll()
    }

    onAccepted: {
        const cleanName = nameInput.text.trim()
        const cleanPassword = passwordInput.text
        const cleanSsid = ssidInput.text.trim()
        const cleanPort = portInput.text.trim()

        if (targetIndex && targetIndex.valid){
            projectTreeModel.updateNodeAtIndex(targetIndex,
                                               cleanName,
                                               "",
                                               "",
                                               cleanPassword,
                                               cleanSsid,
                                               cleanPort)
        }
    }
}
