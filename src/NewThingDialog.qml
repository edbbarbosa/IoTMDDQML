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
    property string pendingKind: "Component"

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
            text: qsTr("Description:")
        }

        TextField {
            id: descriptionInput
            Layout.fillWidth: true
            selectByMouse: true
            onAccepted: rootDialog.accept()
        }
    }

    onOpened: {
        nameInput.text = ""
        descriptionInput.text = ""
        nameInput.forceActiveFocus()
    }

    onAccepted: {
        const cleanName = nameInput.text.trim()
        const cleanDesc = descriptionInput.text.trim()

        if (cleanName.length > 0 &&
                cleanDesc.length > 0 &&
                targetIndex &&
                targetIndex.valid) {
            projectTreeModel.addChildToIndex(targetIndex,
                                             cleanName,
                                             rootDialog.pendingKind,
                                             cleanDesc)
            thingCreated(targetIndex,
                         rootDialog.pendingKind,
                         cleanName,
                         cleanDesc)
        }
    }
}
