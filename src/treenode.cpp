#include "treenode.h"

QString TreeNode::name() const {
    return m_name;
}

QString TreeNode::user() const {
    return m_user;
}

QString TreeNode::password() const {
    return m_password;
}

QString TreeNode::ssid() const {
    return m_ssid;
}

QString TreeNode::port() const {
    return m_port;
}

QString TreeNode::description() const {
    return m_description;
}

QString TreeNode::tone() const {
    return m_tone;
}

QString TreeNode::volume() const {
    return m_volume;
}

QString TreeNode::portType() const {
    return m_portType;
}

QString TreeNode::pinType() const {
    return m_pinType;
}

QString TreeNode::pinId() const {
    return m_pinId;
}

bool TreeNode::publish() const {
    return m_publish;
}

bool TreeNode::subscribe() const {
    return m_subscribe;
}

TreeNode *TreeNode::parent() const {
    return m_parent;
}

const QVector<TreeNode *> &TreeNode::children() const {
    return m_children;
}

int TreeNode::row() const {
    if (!m_parent)
        return 0;
    return m_parent->m_children.indexOf(const_cast<TreeNode *>(this));
}

void TreeNode::appendChild(TreeNode *child){
    m_children.append(child);
}

void TreeNode::removeChild(TreeNode *child){
    const int idx = m_children.indexOf(child);
    if (idx >= 0) {
        m_children.removeAt(idx);
        delete child;
    }
}

QString TreeNode::formattedLabel() const {
    switch (m_kind) {
    case Project:
        return QStringLiteral("<<%1>>").arg(m_name);
    case Thing:
        return QStringLiteral("<<Thing>> %1").arg(m_name);
    case Server:
        return QStringLiteral("<<Server>>");
    case Protocol:
        return QStringLiteral("<<Protocol>>");
    case Component:
        return QStringLiteral("<<Component>> %1").arg(m_name);
    case Controller:
        return QStringLiteral("<<Controller>> %1").arg(m_name);
    case Port:
        return QStringLiteral("<<Port>> %1").arg(m_name);
    case Topic:
        return QStringLiteral("<<Topic>> %1").arg(m_name);
    }
    return m_name;
}

QString TreeNode::kindString() const {
    switch (m_kind) {
    case Project:
        return QStringLiteral("Project");
    case Thing:
        return QStringLiteral("Thing");
    case Server:
        return QStringLiteral("Server");
    case Protocol:
        return QStringLiteral("Protocol");
    case Component:
        return QStringLiteral("Component");
    case Controller:
        return QStringLiteral("Controller");
    case Port:
        return QStringLiteral("Port");
    case Topic:
        return QStringLiteral("Topic");
    }
    return {};
}

QString TreeNode::componentType() const {
    return m_componentType;
}

void TreeNode::setDescription(const QString &description) {
    m_description = description;
}

void TreeNode::setName(const QString &name) {
    m_name = name;
}

void TreeNode::setPassword(const QString &password) {
    m_password = password;
}

void TreeNode::setSsid(const QString &ssid) {
    m_ssid = ssid;
}

void TreeNode::setPort(const QString &port) {
    m_port = port;
}

void TreeNode::setUser(const QString &user) {
    m_user = user;
}

void TreeNode::setTone(const QString &tone) {
    m_tone = tone;
}

void TreeNode::setVolume(const QString &volume) {
    m_volume = volume;
}

void TreeNode::setComponentType(const QString &componentType) {
    m_componentType = componentType;
}

void TreeNode::setPortType(const QString &portType) {
    m_portType = portType;
}

void TreeNode::setPinType(const QString &pinType) {
    m_pinType = pinType;
}

void TreeNode::setPinId(const QString &pinId) {
    m_pinId = pinId;
}

void TreeNode::setPublish(bool publish) {
    m_publish = publish;
}

void TreeNode::setSubscribe(bool subscribe) {
    m_subscribe = subscribe;
}

QJsonObject TreeNode::toJson() const {
    QJsonObject obj;
    obj["text"] = formattedLabel();
    obj["type"] = static_cast<int>(m_kind);

    if (m_kind == Project){
    } else if (m_kind == Server) {
        if (!m_name.isEmpty())
            obj["name"] = m_name;
        if (!m_ssid.isEmpty())
            obj["ssid"] = m_ssid;
        if (!m_password.isEmpty())
            obj["password"] = m_password;
        if (!m_port.isEmpty())
            obj["port"] = m_port;
        if (!m_description.isEmpty())
            obj["description"] = m_description;
    } else if (m_kind == Protocol) {
        if (!m_name.isEmpty())
            obj["name"] = m_name;
        if (!m_user.isEmpty())
            obj["user"] = m_user;
        if (!m_password.isEmpty())
            obj["password"] = m_password;
    } else if (m_kind == Thing) {
        obj["thingName"] = m_name;
        obj["thingDescription"] = m_description;
    } else if (m_kind == Component) {
        obj["compType"] = m_componentType;
        obj["compName"] = m_name;
        obj["compTone"] = m_tone;
        obj["compVol"] = m_volume;
    } else if (m_kind == Controller) {
        obj["ctrlName"] = m_name;
        obj["ctrlType"] = m_componentType;
    } else if (m_kind == Port) {
        obj["portName"] = m_name;
        obj["portId"] = m_pinId;
        obj["portType"] = m_portType;
        obj["portPin"] = m_pinType;
    } else if (m_kind == Topic) {
        obj["topicName"] = m_name;
        QString topicMode;
        if (m_publish && m_subscribe) {
            topicMode = QStringLiteral("Publish/Subscribe");
        } else if (m_publish) {
            topicMode = QStringLiteral("Publish");
        } else if (m_subscribe) {
            topicMode = QStringLiteral("Subscribe");
        }
        obj["topicTopic"] = topicMode;
    } else {
        if (!m_name.isEmpty())
            obj["name"] = m_name;
        if (!m_description.isEmpty())
            obj["description"] = m_description;
    }

    if (!m_children.isEmpty()) {
        QJsonArray childrenArray;
        for (const TreeNode *child : m_children) {
            childrenArray.append(child->toJson());
        }
        obj["children"] = childrenArray;
    }

    return obj;
}

void TreeNode::clearChildren() {
    qDeleteAll(m_children);
    m_children.clear();
}
