#ifndef TREENODE_H
#define TREENODE_H
#include <QAbstractItemModel>
#include <QStringList>
#include <QVector>
#include <QJsonObject>
#include <QJsonArray>

class TreeNode
{
public:
    enum Kind {
        Project = 101,
        Server = 102,
        Protocol = 103,
        Thing = 104,
        Component = 105,
        Controller = 106,
        Port = 107,
        Topic = 108
    };
    TreeNode(Kind kind,
             const QString &name,
             TreeNode *parent = nullptr,
             const QString &description = QString(),
             const QString &password = QString(),
             const QString &ssid = QString(),
             const QString &port = QString()) :
        m_kind(kind),
        m_name(name),
        m_parent(parent),
        m_description(description),
        m_password(password),
        m_ssid(ssid),
        m_port(port)
    {}
    ~TreeNode() {
        qDeleteAll(m_children);
    }
    Kind kind() const {
        return m_kind;
    };
    QString name() const;
    QString user() const;
    QString description() const;
    QString password() const;
    QString ssid() const;
    QString port() const;
    QString tone() const;
    QString volume() const;
    QString componentType() const;
    QString portType() const;
    QString pinType() const;
    QString pinId() const;
    bool publish() const;
    bool subscribe() const;
    void setDescription(const QString &description);
    void setName(const QString &name);
    void setPassword(const QString &password);
    void setSsid(const QString &ssid);
    void setPort(const QString &port);
    void setUser(const QString &user);
    void setTone(const QString &tone);
    void setVolume(const QString &volume);
    void setComponentType(const QString &componentType);
    void setPortType(const QString &portType);
    void setPinType(const QString &pinType);
    void setPinId(const QString &pinId);
    void setPublish(bool publish);
    void setSubscribe(bool subscribe);
    TreeNode *parent() const;
    const QVector<TreeNode *> &children() const;
    int row() const;
    void appendChild(TreeNode *child);
    void removeChild(TreeNode *child);
    QString formattedLabel() const;
    QString kindString() const;
    QJsonObject toJson() const;
    void clearChildren();
private:
    Kind m_kind;
    QString m_name;
    QString m_description;
    QString m_password;
    QString m_ssid;
    QString m_port;
    QString m_user;
    QString m_tone;
    QString m_volume;
    QString m_componentType;
    QString m_portType;
    QString m_pinType;
    QString m_pinId;
    bool m_publish = false;
    bool m_subscribe = false;
    TreeNode *m_parent;
    QVector<TreeNode *> m_children;
};

#endif // TREENODE_H
