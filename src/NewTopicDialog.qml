import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: rootDialog
    title: qsTr("New %1").arg(pendingKind || qsTr("item"))
    modal: true
    anchors.centerIn: parent
    standardButtons: Dialog.Ok | Dialog.Cancel

    property var targetIndex: null
    property string pendingKind: "Topic"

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
            text: qsTr("Topic:")
        }

        CheckBox {
            id: chkPublish
            text: "Publish"
        }

        CheckBox {
            id: chkSubscribe
            text: "Subscribe"
        }
    }

    onOpened: {
        nameInput.text = ""
        chkPublish.checked = false
        chkSubscribe.checked = false
        nameInput.forceActiveFocus()
    }

    onAccepted: {
        const cleanName = nameInput.text.trim()

        if (cleanName.length > 0 && targetIndex && targetIndex.valid) {
            projectTreeModel.addChildToIndex(targetIndex,
                                             cleanName,
                                             rootDialog.pendingKind,
                                             "",
                                             "",
                                             "",
                                             "",
                                             "",
                                             "",
                                             "",
                                             chkPublish.checked,
                                             chkSubscribe.checked)
        }
    }
}
