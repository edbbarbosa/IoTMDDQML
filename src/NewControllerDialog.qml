import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: rootDialog
    title: qsTr("Create %1").arg(pendingKind || qsTr("item"))
    modal: true
    anchors.centerIn: parent
    standardButtons: Dialog.Ok | Dialog.Cancel

    property var targetIndex: null
    property string pendingKind: "Controller"

    contentItem: ColumnLayout {
        spacing: 8

        Label {
            text: qsTr("%1 name:").arg(rootDialog.pendingKind || qsTr("Item"))
        }

        TextField {
            id: nameInput
            Layout.fillWidth: true
            placeholderText: qsTr("Enter name")
            selectByMouse: true
            onAccepted: rootDialog.accept()
        }

        Label {
            text: qsTr("Type:")
        }

        ComboBox {
            id: typeCombo
            model: ["ESP32", "Arduino Uno"]
        }
    }

    onOpened: {
        nameInput.text = ""
        typeCombo.currentIndex = 0
        nameInput.forceActiveFocus()
    }

    onAccepted: {
        const cleanName = nameInput.text.trim()
        const cleanControllerType = typeCombo.currentText.trim()

        if (cleanName.length > 0 &&
                cleanControllerType.length > 0 &&
                targetIndex &&
                targetIndex.valid) {
            projectTreeModel.addChildToIndex(targetIndex,
                                             cleanName,
                                             rootDialog.pendingKind,
                                             "",
                                             "",
                                             "",
                                             cleanControllerType)

        }
    }
}
