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
    property string pendingKind: "Port"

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

        RowLayout {
            Label {
                text: qsTr("Port type:")
            }

            ButtonGroup {
                id: portTypeGroup
            }

            RadioButton {
                text: qsTr("Analogic")
                ButtonGroup.group: portTypeGroup
            }

            RadioButton {
                text: qsTr("Digital")
                ButtonGroup.group: portTypeGroup
            }
        }

        RowLayout {
            Label {
                text: qsTr("Pin type:")
            }

            ButtonGroup {
                id: pinTypeGroup
            }

            RadioButton {
                text: qsTr("Input")
                ButtonGroup.group: pinTypeGroup
            }

            RadioButton {
                text: qsTr("Output")
                ButtonGroup.group: pinTypeGroup
            }
        }

        Label {
            text: qsTr("Pin ID:")
        }

        TextField {
            id: idInput
            Layout.fillWidth: true
            placeholderText: qsTr("Enter name")
            selectByMouse: true
            onAccepted: rootDialog.accept()
        }
    }

    onOpened: {
        nameInput.text = ""
        idInput.text = ""
        if (portTypeGroup.checkedButton)
            portTypeGroup.checkedButton.checked = false
        if (pinTypeGroup.checkedButton)
            pinTypeGroup.checkedButton.checked = false
        nameInput.forceActiveFocus()
    }

    onAccepted: {
        const cleanName = nameInput.text.trim()
        const cleanPortType = portTypeGroup.checkedButton
                            ? portTypeGroup.checkedButton.text.trim()
                            : ""
        const cleanPinType = pinTypeGroup.checkedButton
                           ? pinTypeGroup.checkedButton.text.trim()
                           : ""
        const cleanPinId = idInput.text.trim()

        if (cleanName.length > 0 &&
                cleanPortType.length > 0 &&
                cleanPinType.length > 0 &&
                cleanPinId.length > 0 &&
                targetIndex &&
                targetIndex.valid) {
            projectTreeModel.addChildToIndex(targetIndex,
                                             cleanName,
                                             rootDialog.pendingKind,
                                             "",
                                             "",
                                             "",
                                             "",
                                             cleanPortType,
                                             cleanPinType,
                                             cleanPinId)
        }
    }
}
