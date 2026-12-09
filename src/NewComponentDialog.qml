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

    contentItem: RowLayout {
        spacing: 16
        width: rootDialog.availableWidth

        ColumnLayout {
            spacing: 4
            Layout.alignment: Qt.AlignTop | Qt.AlignLeft

            Label {
                text: qsTr("Components:")
                Layout.alignment: Qt.AlignLeft
            }

            ButtonGroup {
                id: componentGroup
            }

            RadioButton {
                text: qsTr("LED")
                ButtonGroup.group: componentGroup
            }

            RadioButton {
                text: qsTr("Buzzer")
                ButtonGroup.group: componentGroup
            }

            RadioButton {
                text: qsTr("Sensor")
                ButtonGroup.group: componentGroup
            }

            RadioButton {
                text: qsTr("Timer")
                ButtonGroup.group: componentGroup
            }

            RadioButton {
                text: qsTr("Button")
                ButtonGroup.group: componentGroup
            }

            RadioButton {
                text: qsTr("Engine")
                ButtonGroup.group: componentGroup
            }
        }

        ColumnLayout {
            spacing: 4
            Layout.alignment: Qt.AlignTop | Qt.AlignRight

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
                text: qsTr("Properties:")
            }

            Label {
                text: qsTr("Tone:")
            }

            TextField {
                id: toneInput
                Layout.fillWidth: true
                selectByMouse: true
                onAccepted: rootDialog.accept()
            }

            Label {
                text: qsTr("Volume:")
            }

            ComboBox {
                id: volumeCombo
                model: ["Temperature", "Moisture", "Light", "Distance"]
            }
        }
    }

    onOpened: {
        nameInput.text = ""
        toneInput.text = ""
        volumeCombo.currentIndex = 0
        if (componentGroup.checkedButton)
            componentGroup.checkedButton.checked = false
        nameInput.forceActiveFocus()
    }

    onAccepted: {
        const cleanName = nameInput.text.trim()
        const cleanComponentType = componentGroup.checkedButton
                                 ? componentGroup.checkedButton.text.trim()
                                 : ""
        const cleanTone = toneInput.text.trim()
        const cleanVolume = volumeCombo.currentText.trim()

        if (cleanName.length > 0 &&
                cleanComponentType.length > 0 &&
                cleanTone.length > 0 &&
                cleanVolume.length > 0 &&
                targetIndex &&
                targetIndex.valid) {
            projectTreeModel.addChildToIndex(targetIndex,
                                             cleanName,
                                             rootDialog.pendingKind,
                                             "",
                                             cleanTone,
                                             cleanVolume,
                                             cleanComponentType)
        }
    }
}
