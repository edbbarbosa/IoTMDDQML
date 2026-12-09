#ifndef PROJECTTREEMODEL_H
#define PROJECTTREEMODEL_H
#include "treenode.h"
#include <QFile>

class ProjectTreeModel : public QAbstractItemModel
{
    Q_OBJECT
    Q_PROPERTY(bool hasUnsavedChanges READ hasUnsavedChanges NOTIFY hasUnsavedChangesChanged)
public:
    enum Roles {
        NodeTextRole = Qt::UserRole + 1,
        NodeKindRole,
        NodeDescriptionRole,
        NodeUserRole,
        NodePasswordRole,
        NodeSsidRole,
        NodePortRole,
        NodeToneRole,
        NodeVolumeRole,
        NodeComponentTypeRole,
        NodePortTypeRole,
        NodePinTypeRole,
        NodePinIdRole,
        NodePublishRole,
        NodeSubscribeRole,
        NodeNameRole
    };
    explicit ProjectTreeModel(QObject *parent = nullptr) :
        QAbstractItemModel(parent), m_root(new TreeNode(TreeNode::Project, "root")){
        setupSampleData();
    }
    ~ProjectTreeModel() override {
        delete m_root;
    }
    QHash<int, QByteArray> roleNames() const override;
    QModelIndex index(int row, int column, const QModelIndex &parent = QModelIndex()) const override;
    QModelIndex parent(const QModelIndex &child) const override;
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    int columnCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int tole = Qt::DisplayRole) const override;
    bool hasUnsavedChanges() const;
    Q_INVOKABLE void addChildToIndex(const QModelIndex &parentIndex,
                                     const QString &childName = QStringLiteral("New Thing"),
                                     const QString &childKindStr = QString(),
                                     const QString &childDescription = QString(),
                                     const QString &childTone = QString(),
                                     const QString &childVolume = QString(),
                                     const QString &childComponentType = QString(),
                                     const QString &childPortType = QString(),
                                     const QString &childPinType = QString(),
                                     const QString &childPinId = QString(),
                                     const bool &childPublish = false,
                                     const bool &childSubscribe = false);
    Q_INVOKABLE void updateNodeAtIndex(const QModelIndex &targetIndex,
                                       const QString &newName,
                                       const QString &newDescription = QString(),
                                       const QString &newUser = QString(),
                                       const QString &newPassword = QString(),
                                       const QString &newSsid = QString(),
                                       const QString &newPort = QString());
    Q_INVOKABLE bool saveToJson(const QUrl &fileUrl) const;
    Q_INVOKABLE bool removeNodeAtIndex(const QModelIndex &targetIndex);
    Q_INVOKABLE bool loadFromJson(const QUrl &fileUrl);
    Q_INVOKABLE void markSaved();
private:
    void setupSampleData();
    TreeNode *nodeFromJson(const QJsonObject &obj, TreeNode *parent);
    TreeNode *m_root;
    bool m_hasUnsavedChanges = false;
    void setHasUnsavedChanges(bool modified);
signals:
    void hasUnsavedChangesChanged();
};

#endif // PROJECTTREEMODEL_H
