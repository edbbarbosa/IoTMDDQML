#include "projecttreemodel.h"

QHash<int, QByteArray> ProjectTreeModel::roleNames() const {
    return {
        { Qt::DisplayRole, "display" },
        { NodeTextRole, "nodeText" },
        { NodeKindRole, "nodeKind" },
        { NodeDescriptionRole, "nodeDescription" },
        { NodeUserRole, "nodeUser"},
        { NodePasswordRole, "nodePassword" },
        { NodeSsidRole, "nodeSsid" },
        { NodePortRole, "nodePort" },
        { NodeToneRole, "nodeTone" },
        { NodeVolumeRole, "nodeVolume" },
        { NodeComponentTypeRole, "nodeComponentType"},
        { NodePortTypeRole, "nodePortType" },
        { NodePinTypeRole, "nodePinType" },
        { NodePinIdRole, "nodePinId" },
        { NodePublishRole, "nodePublish" },
        { NodeSubscribeRole, "nodeSubscribe" },
        { NodeNameRole, "nodeName" }
    };
}

QModelIndex ProjectTreeModel::index(int row, int column, const QModelIndex &parent) const {
    if (!hasIndex(row, column, parent))
        return {};

    TreeNode *parentNode = parent.isValid()
                               ? static_cast<TreeNode *>(parent.internalPointer())
                               : m_root;

    TreeNode *childNode = parentNode->children().value(row, nullptr);
    if (!childNode)
        return {};

    return createIndex(row, column, childNode);
}

QModelIndex ProjectTreeModel::parent(const QModelIndex &child) const {
    if (!child.isValid())
        return {};

    auto *childNode = static_cast<TreeNode *>(child.internalPointer());
    TreeNode *parentNode = childNode->parent();

    if (!parentNode || parentNode == m_root)
        return {};

    return createIndex(parentNode->row(), 0, parentNode);
}

int ProjectTreeModel::rowCount(const QModelIndex &parent) const {
    if (parent.column() > 0)
        return 0;

    TreeNode *parentNode = parent.isValid()
                               ? static_cast<TreeNode *>(parent.internalPointer())
                               : m_root;

    return parentNode->children().size();
}

int ProjectTreeModel::columnCount(const QModelIndex &parent) const {
    Q_UNUSED(parent)
    return 1;
}

QVariant ProjectTreeModel::data(const QModelIndex &index, int role) const {
    if (!index.isValid())
        return {};

    auto *node = static_cast<TreeNode *>(index.internalPointer());
    if (role == Qt::DisplayRole || role == NodeTextRole)
        return node->formattedLabel();
    if (role == NodeKindRole)
        return node->kindString();
    if (role == NodeDescriptionRole)
        return node->description();
    if (role == NodeUserRole)
        return node->user();
    if (role == NodePasswordRole)
        return node->password();
    if (role == NodeSsidRole)
        return node->ssid();
    if (role == NodePortRole)
        return node->port();
    if (role == NodeToneRole)
        return node->tone();
    if (role == NodeVolumeRole)
        return node->volume();
    if (role == NodeComponentTypeRole)
        return node->componentType();
    if (role == NodePortTypeRole)
        return node->portType();
    if (role == NodePinTypeRole)
        return node->pinType();
    if (role == NodePinIdRole)
        return node->pinId();
    if (role == NodePublishRole)
        return node->publish();
    if (role == NodeSubscribeRole)
        return node->subscribe();
    if (role == NodeNameRole)
        return node->name();
    return {};
}

void ProjectTreeModel::setupSampleData(){
    auto *projA = new TreeNode(TreeNode::Project, "Project", m_root);
    projA->appendChild(new TreeNode(TreeNode::Server, "Server", projA));
    projA->appendChild(new TreeNode(TreeNode::Protocol, "Protocol", projA));
    m_root->appendChild(projA);
}

Q_INVOKABLE void ProjectTreeModel::addChildToIndex(const QModelIndex &parentIndex,
                                                   const QString &childName,
                                                   const QString &childKindStr,
                                                   const QString &childDescription,
                                                   const QString &childTone,
                                                   const QString &childVolume,
                                                   const QString &childComponentType,
                                                   const QString &childPortType,
                                                   const QString &childPinType,
                                                   const QString &childPinId,
                                                   const bool &childPublish,
                                                   const bool &childSubscribe){
    TreeNode *parentNode = parentIndex.isValid()
    ? static_cast<TreeNode *>(parentIndex.internalPointer())
    : m_root;

    if (!parentNode)
        return;

    TreeNode::Kind childKind = TreeNode::Server;

    if (childKindStr == QStringLiteral("Thing")){
        childKind = TreeNode::Thing;
    } else if (childKindStr == QStringLiteral("Component")) {
        childKind = TreeNode::Component;
    } else if (childKindStr == QStringLiteral("Controller")) {
        childKind = TreeNode::Controller;
    } else if (childKindStr == QStringLiteral("Protocol")) {
        childKind = TreeNode::Protocol;
    } else if (childKindStr == QStringLiteral("Server")) {
        childKind = TreeNode::Server;
    } else if (childKindStr == QStringLiteral("Port")) {
        childKind = TreeNode::Port;
    } else if (childKindStr == QStringLiteral("Topic")) {
        childKind = TreeNode::Topic;
    } else {
        if (parentNode->kind() == TreeNode::Project)
            childKind = TreeNode::Server;
        else if (parentNode->kind() == TreeNode::Server)
            childKind = TreeNode::Protocol;
    }

    const int newRow = parentNode->children().size();
    beginInsertRows(parentIndex, newRow, newRow);

    auto *newChild = new TreeNode(childKind, childName, parentNode, childDescription.trimmed());
    if (childKind == TreeNode::Component) {
        newChild->setComponentType(childComponentType.trimmed());
        newChild->setTone(childTone.trimmed());
        newChild->setVolume(childVolume.trimmed());
    } else if (childKind == TreeNode::Controller) {
        newChild->setComponentType(childComponentType.trimmed());
    } else if (childKind == TreeNode::Port) {
        newChild->setPortType(childPortType.trimmed());
        newChild->setPinType(childPinType.trimmed());
        newChild->setPinId(childPinId.trimmed());
    } else if (childKind == TreeNode::Topic) {
        newChild->setPublish(childPublish);
        newChild->setSubscribe(childSubscribe);
    }
    parentNode->appendChild(newChild);

    endInsertRows();
    setHasUnsavedChanges(true);
}

void ProjectTreeModel::updateNodeAtIndex(const QModelIndex &targetIndex,
                                         const QString &newName,
                                         const QString &newDescription,
                                         const QString &newUser,
                                         const QString &newPassword,
                                         const QString &newSsid,
                                         const QString &newPort) {
    if (!targetIndex.isValid())
        return;

    auto *node = static_cast<TreeNode *>(targetIndex.internalPointer());
    if (!node || node == m_root)
        return;

    //if (node->kind() != TreeNode::Server /*&& node->kind() != TreeNode::Protocol*/)
    node->setName(newName.trimmed());

    if (node->kind() == TreeNode::Server){
        node->setDescription(newDescription.trimmed());
        node->setUser(newUser.trimmed());
        node->setPassword(newPassword);
        node->setSsid(newSsid.trimmed());
        node->setPort(newPort.trimmed());
    } else if (node->kind() == TreeNode::Protocol) {
        node->setUser(newUser.trimmed());
        node->setPassword(newPassword);
    }

    emit dataChanged(targetIndex, targetIndex, {
                                                   Qt::DisplayRole,
                                                   ProjectTreeModel::NodeTextRole,
                                                   ProjectTreeModel::NodeDescriptionRole,
                                                   ProjectTreeModel::NodeUserRole,
                                                   ProjectTreeModel::NodePasswordRole,
                                                   ProjectTreeModel::NodeSsidRole,
                                                   ProjectTreeModel::NodePortRole,
                                                   ProjectTreeModel::NodeNameRole
                                               });
    setHasUnsavedChanges(true);
}

bool ProjectTreeModel::saveToJson(const QUrl &fileUrl) const {
    const QString localPath = fileUrl.isLocalFile() ? fileUrl.toLocalFile() : fileUrl.toString();

    QFile file(localPath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        qWarning() << "Não foi possível abrir o ficheiro para escrita:" << file.errorString();
        return false;
    }

    QJsonArray rootArray;
    for (const TreeNode *child : m_root->children()) {
        rootArray.append(child->toJson());
    }

    QJsonDocument doc(rootArray);
    file.write(doc.toJson(QJsonDocument::Indented));
    file.close();

    const_cast<ProjectTreeModel *>(this)->setHasUnsavedChanges(false);
    return true;
}

bool ProjectTreeModel::removeNodeAtIndex(const QModelIndex &targetIndex) {
    if (!targetIndex.isValid())
        return false;

    auto *node = static_cast<TreeNode *>(targetIndex.internalPointer());
    if (!node || node == m_root)
        return false;

    const TreeNode::Kind kind = node->kind();
    if (kind != TreeNode::Thing &&
        kind != TreeNode::Component &&
        kind != TreeNode::Controller &&
        kind != TreeNode::Port &&
        kind != TreeNode::Topic)
        return false;

    TreeNode *parentNode = node->parent();
    if (!parentNode)
        return false;

    const int row = targetIndex.row();
    const QModelIndex parentIndex = parent(targetIndex);

    beginRemoveRows(parentIndex, row, row);
    parentNode->removeChild(node);
    endRemoveRows();

    setHasUnsavedChanges(true);
    return true;
}

TreeNode *ProjectTreeModel::nodeFromJson(const QJsonObject &obj, TreeNode *parent){
    TreeNode::Kind kind = TreeNode::Thing;

    if (obj.contains(QStringLiteral("type")) && obj.value(QStringLiteral("type")).isDouble()) {
        const int rawType = obj.value(QStringLiteral("type")).toInt(-1);
        if (rawType >= TreeNode::Project && rawType <= TreeNode::Topic) {
            kind = static_cast<TreeNode::Kind>(rawType);
        } else if (rawType >= 0 && rawType <= 7) {
            // Compatibilidade caso exista algum ficheiro antigo com tipos 0..7
            kind = static_cast<TreeNode::Kind>(rawType + 101);
        }
    } else {
        const QString kindStr = obj.value(QStringLiteral("kind")).toString();
        if (kindStr == QStringLiteral("Project")) kind = TreeNode::Project;
        else if (kindStr == QStringLiteral("Thing")) kind = TreeNode::Thing;
        else if (kindStr == QStringLiteral("Server")) kind = TreeNode::Server;
        else if (kindStr == QStringLiteral("Protocol")) kind = TreeNode::Protocol;
        else if (kindStr == QStringLiteral("Component")) kind = TreeNode::Component;
        else if (kindStr == QStringLiteral("Controller")) kind = TreeNode::Controller;
        else if (kindStr == QStringLiteral("Port")) kind = TreeNode::Port;
        else if (kindStr == QStringLiteral("Topic")) kind = TreeNode::Topic;
    }

    QString name = obj.value(QStringLiteral("name")).toString();

    if (kind == TreeNode::Project) {
        if (name.isEmpty()) {
            QString rawText = obj.value(QStringLiteral("text")).toString().trimmed();
            rawText.remove(QStringLiteral("<<"));
            rawText.remove(QStringLiteral(">>"));
            name = rawText.trimmed().isEmpty() ? QStringLiteral("Project") : rawText.trimmed();
        }
    } else if (kind == TreeNode::Thing) {
        if (obj.contains(QStringLiteral("thingName")))
            name = obj.value(QStringLiteral("thingName")).toString();
    } else if (kind == TreeNode::Component) {
        if (obj.contains(QStringLiteral("compName")))
            name = obj.value(QStringLiteral("compName")).toString();
    } else if (kind == TreeNode::Controller) {
        if (obj.contains(QStringLiteral("ctrlName")))
            name = obj.value(QStringLiteral("ctrlName")).toString();
    } else if (kind == TreeNode::Port) {
        if (obj.contains(QStringLiteral("portName")))
            name = obj.value(QStringLiteral("portName")).toString();
    } else if (kind == TreeNode::Topic) {
        if (obj.contains(QStringLiteral("topicName")))
            name = obj.value(QStringLiteral("topicName")).toString();
    } else if (kind == TreeNode::Server || kind == TreeNode::Protocol) {
        if (name.isEmpty()) {
            QString rawText = obj.value(QStringLiteral("text")).toString().trimmed();
            rawText.remove(QStringLiteral("<<"));
            rawText.remove(QStringLiteral(">>"));
            name = rawText.trimmed().isEmpty()
                       ? (kind == TreeNode::Server ? QStringLiteral("Server") : QStringLiteral("Protocol"))
                       : rawText.trimmed();
        }
    }

    auto *node = new TreeNode(kind, name, parent);

    if (obj.contains(QStringLiteral("thingDescription")))
        node->setDescription(obj.value(QStringLiteral("thingDescription")).toString());
    else
        node->setDescription(obj.value(QStringLiteral("description")).toString());

    node->setUser(obj.value(QStringLiteral("user")).toString());
    node->setPassword(obj.value(QStringLiteral("password")).toString());
    node->setSsid(obj.value(QStringLiteral("ssid")).toString());
    node->setPort(obj.value(QStringLiteral("port")).toString());

    if (kind == TreeNode::Component) {
        node->setComponentType(obj.value(QStringLiteral("compType")).toString(
            obj.value(QStringLiteral("componentType")).toString()));
        node->setTone(obj.value(QStringLiteral("compTone")).toString(
            obj.value(QStringLiteral("tone")).toString()));
        node->setVolume(obj.value(QStringLiteral("compVol")).toString(
            obj.value(QStringLiteral("volume")).toString()));
    } else if (kind == TreeNode::Controller) {
        node->setComponentType(obj.value(QStringLiteral("ctrlType")).toString(
            obj.value(QStringLiteral("componentType")).toString()));
    } else if (kind == TreeNode::Port) {
        node->setPortType(obj.value(QStringLiteral("portType")).toString());
        node->setPinType(obj.value(QStringLiteral("portPin")).toString(
            obj.value(QStringLiteral("pinType")).toString()));
        node->setPinId(obj.value(QStringLiteral("portId")).toString(
            obj.value(QStringLiteral("pinId")).toString()));
    } else if (kind == TreeNode::Topic) {
        const QString topicMode = obj.value(QStringLiteral("topicTopic")).toString().trimmed();
        const bool pub = obj.contains(QStringLiteral("publish"))
                             ? obj.value(QStringLiteral("publish")).toBool(false)
                             : topicMode.contains(QStringLiteral("Publish"), Qt::CaseInsensitive);
        const bool sub = obj.contains(QStringLiteral("subscribe"))
                             ? obj.value(QStringLiteral("subscribe")).toBool(false)
                             : topicMode.contains(QStringLiteral("Subscribe"), Qt::CaseInsensitive);
        node->setPublish(pub);
        node->setSubscribe(sub);
    }

    const QJsonArray childrenArr = obj.value(QStringLiteral("children")).toArray();
    for (const QJsonValue &val : childrenArr) {
        if (val.isObject()) {
            TreeNode *child = nodeFromJson(val.toObject(), node);
            if (child)
                node->appendChild(child);
        }
    }

    return node;
}

bool ProjectTreeModel::loadFromJson(const QUrl &fileUrl) {
    const QString localPath = fileUrl.isLocalFile() ? fileUrl.toLocalFile() : fileUrl.toString();

    QFile file(localPath);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qWarning() << "Não foi possível abrir o ficheiro para leitura:" << file.errorString();
        return false;
    }

    QJsonParseError parseError;
    const QJsonDocument doc = QJsonDocument::fromJson(file.readAll(), &parseError);
    file.close();

    if (parseError.error != QJsonParseError::NoError || doc.isNull() || !doc.isArray()) {
        qWarning() << "JSON inválido ou formato raiz não é array:" << parseError.errorString();
        return false;
    }

    beginResetModel();
    m_root->clearChildren();

    const QJsonArray rootArray = doc.array();
    for (const QJsonValue &val : rootArray) {
        if (val.isObject()) {
            TreeNode *proj = nodeFromJson(val.toObject(), m_root);
            if (proj)
                m_root->appendChild(proj);
        }
    }

    endResetModel();
    setHasUnsavedChanges(false);
    return true;
}

bool ProjectTreeModel::hasUnsavedChanges() const {
    return m_hasUnsavedChanges;
}

void ProjectTreeModel::setHasUnsavedChanges(bool modified) {
    if (m_hasUnsavedChanges == modified)
        return;
    m_hasUnsavedChanges = modified;
    emit hasUnsavedChangesChanged();
}

void ProjectTreeModel::markSaved() {
    setHasUnsavedChanges(false);
}
