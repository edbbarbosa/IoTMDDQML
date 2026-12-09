import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow {
    id: root
    width: 900
    height: 600
    visible: true
    title: "IoTMDDQML"

    property bool allowClose: false
    property bool quitAfterSave: false
    property url currentFileUrl: ""

    function triggerSave(quitAfter = false) {
        root.quitAfterSave = quitAfter
        if (root.currentFileUrl.toString().length > 0) {
            const ok = projectTreeModel.saveToJson(root.currentFileUrl)
            if (ok) {
                if (root.quitAfterSave) {
                    root.allowClose = true
                    root.close()
                }
            } else {
                root.quitAfterSave = false
                console.error("Failed to save the JSON file.")
            }
        } else {
            saveJsonDialog.open()
        }
    }

    function triggerSaveAs(quitAfter = false) {
        root.quitAfterSave = quitAfter
        if (root.currentFileUrl.toString().length > 0) {
            saveJsonDialog.selectedFile = root.currentFileUrl
        }
        saveJsonDialog.open()
    }

    onClosing: (close) => {
                   if (allowClose || !projectTreeModel.hasUnsavedChanges) {
                       close.accepted = true
                       return
                   }
                   close.accepted = false
                   saveChangesDialog.open()
               }

    FileDialog {
        id: saveJsonDialog
        title: qsTr("Save Project as JSON")
        fileMode: FileDialog.SaveFile
        nameFilters: ["JSON files (*.json)", "All files (*)"]
        defaultSuffix: "json"
        onAccepted: {
            const ok = projectTreeModel.saveToJson(selectedFile)
            if (ok) {
                root.currentFileUrl = selectedFile
                if (root.quitAfterSave) {
                    root.allowClose = true
                    root.close()
                }
            } else {
                root.quitAfterSave = false
                console.error("Failed to save the JSON file.")
            }
        }
        onRejected: {
            root.quitAfterSave = false
        }
    }

    MessageDialog {
        id: saveChangesDialog
        title: qsTr("Save changes")
        text: qsTr("Do you want to save the changes made to the tree before closing?")
        buttons: MessageDialog.Save | MessageDialog.Discard | MessageDialog.Cancel

        onButtonClicked: (button, role) => {
                             if (button === MessageDialog.Save) {
                                 root.triggerSave(true)
                             } else if (button === MessageDialog.Discard) {
                                 root.allowClose = true
                                 root.close()
                             } else {
                                 root.quitAfterSave = false
                             }
                         }
    }

    FileDialog {
        id: openJsonDialog
        title: qsTr("Open Project JSON")
        fileMode: FileDialog.OpenFile
        nameFilters: ["JSON files (*.json)", "All files (*)"]
        onAccepted: {
            const ok = projectTreeModel.loadFromJson(selectedFile)
            if (ok) {
                root.currentFileUrl = selectedFile
                treeView.expandRecursively()
            } else {
                console.error("Failed to load the JSON file.")
            }
        }
    }

    NewThingDialog {
        id: newThingDialog
    }

    EditServerDialog {
        id: editServerDialog
    }

    EditProtocolDialog {
        id: editProtocolDialog
    }

    NewComponentDialog {
        id: newComponentDialog
    }

    NewControllerDialog {
        id: newControllerDialog
    }

    NewPortDialog {
        id: newPortDialog
    }

    NewTopicDialog {
        id: newTopicDialog
    }

    Menu {
        id: contextMenu
        property var targetIndex: null
        property string targetKind: ""

        MenuItem {
            text: qsTr("Create new thing")
            visible: contextMenu.targetKind === "Project"
            height: visible ? implicitHeight : 0
            onTriggered: {
                newThingDialog.targetIndex = contextMenu.targetIndex
                newThingDialog.pendingKind = "Thing"
                newThingDialog.open()
            }
        }

        MenuItem {
            text: qsTr("Add Component")
            visible: contextMenu.targetKind === "Thing"
            height: visible ? implicitHeight : 0
            onTriggered: {
                newComponentDialog.targetIndex = contextMenu.targetIndex
                newComponentDialog.open()
            }
        }

        MenuItem {
            text: qsTr("Add Controller")
            visible: contextMenu.targetKind === "Thing"
            height: visible ? implicitHeight : 0
            onTriggered: {
                newControllerDialog.targetIndex = contextMenu.targetIndex
                newControllerDialog.open()
            }
        }

        MenuItem {
            text: qsTr("Add Port")
            visible: contextMenu.targetKind === "Component" || contextMenu.targetKind === "Controller"
            height: visible ? implicitHeight : 0
            onTriggered: {
                newPortDialog.targetIndex = contextMenu.targetIndex
                newPortDialog.open()
            }
        }

        MenuItem {
            text: qsTr("Add Topic")
            visible: contextMenu.targetKind === "Component"
            height: visible ? implicitHeight : 0
            onTriggered: {
                newTopicDialog.targetIndex = contextMenu.targetIndex
                newTopicDialog.open()
            }
        }

        MenuItem {
            text: qsTr("Edit Server")
            visible: contextMenu.targetKind === "Server"
            height: visible ? implicitHeight : 0
            onTriggered: {
                const idx = contextMenu.targetIndex
                editServerDialog.targetIndex = idx
                editServerDialog.initialName = idx && idx.valid ? String(projectTreeModel.data(idx, 272 /* NodeNameRole */) || "") : ""
                editServerDialog.initialPassword = idx && idx.valid ? String(projectTreeModel.data(idx, 260 /* NodePasswordRole */) || "") : ""
                editServerDialog.initialSsid = idx && idx.valid ? String(projectTreeModel.data(idx, 261 /* NodeSsidRole */) || "") : ""
                editServerDialog.initialPort = idx && idx.valid ? String(projectTreeModel.data(idx, 262 /* NodePortRole */) || "") : ""
                editServerDialog.open()
            }
        }

        MenuItem {
            text: qsTr("Edit Protocol")
            visible: contextMenu.targetKind === "Protocol"
            height: visible ? implicitHeight : 0
            onTriggered: {
                const idx = contextMenu.targetIndex
                editProtocolDialog.targetIndex = idx
                editProtocolDialog.initialName = idx && idx.valid ? String(projectTreeModel.data(idx, 272 /* NodeNameRole */) || "") : ""
                editProtocolDialog.initialUser = idx && idx.valid ? String(projectTreeModel.data(idx, 259 /* NodeUserRole */) || "") : ""
                editProtocolDialog.initialPassword = idx && idx.valid ? String(projectTreeModel.data(idx, 260 /* NodePasswordRole */) || "") : ""
                editProtocolDialog.open()
            }
        }

        MenuSeparator {
            visible: contextMenu.targetKind === "Thing"
                     || contextMenu.targetKind === "Component"
                     || contextMenu.targetKind === "Controller"
                     || contextMenu.targetKind === "Port"
                     || contextMenu.targetKind === "Topic"
        }

        MenuItem {
            text: qsTr("Delete")
            visible: contextMenu.targetKind === "Thing"
                     || contextMenu.targetKind === "Component"
                     || contextMenu.targetKind === "Controller"
                     || contextMenu.targetKind === "Port"
                     || contextMenu.targetKind === "Topic"
            height: visible ? implicitHeight : 0
            onTriggered: {
                if (contextMenu.targetIndex && contextMenu.targetIndex.valid) {
                    projectTreeModel.removeNodeAtIndex(contextMenu.targetIndex)
                    contextMenu.targetIndex = null
                    contextMenu.targetKind = ""
                }
            }
        }
    }

    menuBar: MenuBar {
        Menu {
            title: qsTr("&File")

            Action {
                text: qsTr("&New")
                shortcut: StandardKey.New
                onTriggered: console.log("New file")
            }
            Action {
                text: qsTr("&Open")
                shortcut: StandardKey.Open
                onTriggered: openJsonDialog.open()
            }
            Action {
                text: qsTr("&Save")
                shortcut: StandardKey.Save
                onTriggered: root.triggerSave(false)
            }
            Action {
                text: qsTr("Save &As...")
                shortcut: StandardKey.SaveAs
                onTriggered: root.triggerSaveAs(false)
            }
            Action {
                text: qsTr("&Exit")
                shortcut: StandardKey.Quit
                onTriggered: root.close()
            }
        }

        Menu {
            title: qsTr("&Help")

            Action {
                text: qsTr("&About")
                onTriggered: aboutDialog.open()
            }
        }
    }

    Dialog {
        id: aboutDialog
        title: qsTr("About")
        anchors.centerIn: parent
        standardButtons: Dialog.Ok
        Label {
            text: "<b>IoTMDDQML</b>
<br>
<br>
This program is licensed under the GNU GPL v3.0."
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        ScrollView {
            Layout.preferredWidth: 280
            Layout.fillHeight: true

            TreeView {
                id: treeView
                anchors.fill: parent
                model: projectTreeModel
                selectionModel: ItemSelectionModel {}

                delegate: TreeViewDelegate {
                    id: nodeDelegate
                    required property var index
                    hoverEnabled: true

                    readonly property string baseLabel: model.nodeText ?? model.display ?? ""
                    readonly property string customName: String(
                                                             (index && index.valid ? projectTreeModel.data(index, 272 /* NodeNameRole */) : "")
                                                             ?? model.nodeName
                                                             ?? ""
                                                             ).trim()

                    readonly property bool isFixedLabelKind: model.nodeKind === "Server" || model.nodeKind === "Protocol"
                    readonly property bool isHovered: nodeDelegate.hovered || hoverHandler.hovered

                    text: (isHovered && isFixedLabelKind && customName.length > 0)
                          ? customName
                          : baseLabel

                    readonly property string nodeTooltip: {
                        const directRoleName = (index && index.valid)
                                             ? String(projectTreeModel.data(index, 272 /* NodeNameRole */) ?? "").trim()
                                             : ""
                        const cleanName = directRoleName.length > 0
                                        ? directRoleName
                                        : String(baseLabel).replace(/^<<|>>$/g, "").trim()

                        if (model.nodeKind === "Server") {
                            const rawSsid = (model.nodeSsid !== undefined && model.nodeSsid !== null)
                                          ? model.nodeSsid
                                          : (index && index.valid ? projectTreeModel.data(index, 261) : "")
                            const rawPort = (model.nodePort !== undefined && model.nodePort !== null)
                                          ? model.nodePort
                                          : (index && index.valid ? projectTreeModel.data(index, 262) : "")

                            const ssid = String(rawSsid ?? "").trim()
                            const port = String(rawPort ?? "").trim()

                            const lines = []
                            if (cleanName.length > 0)
                                lines.push("Name: " + cleanName)
                            if (ssid.length > 0)
                                lines.push("SSID: " + ssid)
                            if (port.length > 0)
                                lines.push("Port: " + port)
                            return lines.join("\n")
                        }

                        if (model.nodeKind === "Protocol") {
                            const rawUser = (model.nodeUser !== undefined && model.nodeUser !== null)
                                          ? model.nodeUser
                                          : (index && index.valid ? projectTreeModel.data(index, 259) : "")
                            const user = String(rawUser ?? "").trim()

                            const lines = []
                            if (cleanName.length > 0)
                                lines.push("Name: " + cleanName)
                            if (user.length > 0)
                                lines.push("User: " + user)
                            return lines.join("\n")
                        }

                        if (model.nodeKind === "Thing") {
                            const description = String(model.nodeDescription ?? "").trim()
                            const thingName = cleanName.replace(/^Thing>>\s*/, "").trim()

                            const lines = []
                            if (thingName.length > 0)
                                lines.push("Name: " + thingName)
                            if (description.length > 0)
                                lines.push("Description: " + description)
                            return lines.join("\n")
                        }

                        if (model.nodeKind === "Component") {
                            const componentName = cleanName.replace(/^Component>>\s*/, "").trim()
                            const componentType = String(model.nodeComponentType ?? "").trim()
                            const tone = String(model.nodeTone ?? "").trim()
                            const volume = String(model.nodeVolume ?? "").trim()

                            const lines = []
                            if (componentName.length > 0)
                                lines.push("Name: " + componentName)
                            if (componentType.length > 0)
                                lines.push("Type: " + componentType)
                            if (tone.length > 0)
                                lines.push("Tone: " + tone)
                            if (volume.length > 0)
                                lines.push("Volume: " + volume)
                            return lines.join("\n")
                        }

                        if (model.nodeKind === "Controller") {
                            const controllerName = cleanName.replace(/^Controller>>\s*/, "").trim()
                            const controllerType = String(model.nodeComponentType ?? "").trim()

                            const lines = []
                            if (controllerName.length > 0)
                                lines.push("Name: " + controllerName)
                            if (controllerType.length > 0)
                                lines.push("Type: " + controllerType)
                            return lines.join("\n")
                        }

                        if (model.nodeKind === "Port") {
                            const portName = cleanName.replace(/^Port>>\s*/, "").trim()
                            const portType = String(model.nodePortType ?? "").trim()
                            const pinType = String(model.nodePinType ?? "").trim()
                            const pinId = String(model.nodePinId ?? "").trim()

                            const lines = []
                            if (portName.length > 0)
                                lines.push("Name: " + portName)
                            if (portType.length > 0)
                                lines.push("Port type: " + portType)
                            if (pinType.length > 0)
                                lines.push("Pin type: " + pinType)
                            if (pinId.length > 0)
                                lines.push("Pin ID: " + pinId)
                            return lines.join("\n")
                        }

                        if (model.nodeKind === "Topic") {
                            const topicName = cleanName.replace(/^Topic>>\s*/, "").trim()
                            const isPublish = Boolean(model.nodePublish)
                            const isSubscribe = Boolean(model.nodeSubscribe)

                            const lines = []
                            if (topicName.length > 0)
                                lines.push("Name: " + topicName)
                            lines.push("Publish: " + (isPublish ? "Yes" : "No"))
                            lines.push("Subscribe: " + (isSubscribe ? "Yes" : "No"))
                            return lines.join("\n")
                        }

                        return ""
                    }

                    HoverHandler {
                        id: hoverHandler
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.Stylus
                    }

                    ToolTip {
                        visible: hoverHandler.hovered && nodeDelegate.nodeTooltip.length > 0
                        text: nodeDelegate.nodeTooltip
                        delay: 400
                        timeout: 5000
                    }

                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onTapped: (eventPoint, button) => {
                                      if (model.nodeKind === "Project"
                                          || model.nodeKind === "Thing"
                                          || model.nodeKind === "Server"
                                          || model.nodeKind === "Component"
                                          || model.nodeKind === "Controller"
                                          || model.nodeKind === "Protocol"
                                          || model.nodeKind === "Port"
                                          || model.nodeKind === "Topic"){
                                          const posInTree = treeView.mapFromItem(nodeDelegate, eventPoint.position.x, eventPoint.position.y)
                                          contextMenu.targetIndex = treeView.index(row, column)
                                          contextMenu.targetKind = model.nodeKind
                                          contextMenu.x = posInTree.x
                                          contextMenu.y = posInTree.y
                                          contextMenu.open()
                                      }
                                  }
                    }
                }
                Component.onCompleted: {
                    expandRecursively()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: palette.base

            Label {
                anchors.centerIn: parent
                text: treeView.selectionModel.hasSelection
                      ? "Selected item in tree"
                      : "Select a item in TreeView"
            }
        }
    }
}
