#pragma once

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

class EasyRiceUtils : public QObject
{
    Q_OBJECT
    QML_ELEMENT
public:
    explicit EasyRiceUtils(QObject *parent = nullptr);

    Q_INVOKABLE bool fileExists(const QString &path) const;
    Q_INVOKABLE QString readTextFile(const QString &path) const;
    Q_INVOKABLE bool writeTextFile(const QString &path, const QString &content) const;
    Q_INVOKABLE QString getEnv(const QString &name) const;
    Q_INVOKABLE QString homePath() const;
    Q_INVOKABLE QVariantList getApplications() const;
    Q_INVOKABLE QStringList getWallpapers(const QString &dirPath) const;
    Q_INVOKABLE void launchProcess(const QString &command) const;
};
