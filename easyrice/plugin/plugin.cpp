#include "plugin.h"
#include <QFile>
#include <QTextStream>
#include <QProcessEnvironment>
#include <QDir>
#include <QDirIterator>
#include <QSettings>
#include <QRegularExpression>
#include <QDebug>

EasyRiceUtils::EasyRiceUtils(QObject *parent)
    : QObject(parent)
{
}

bool EasyRiceUtils::fileExists(const QString &path) const
{
    return QFile::exists(path);
}

QString EasyRiceUtils::readTextFile(const QString &path) const
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        return QString();
    }
    
    QTextStream in(&file);
    return in.readAll();
}

bool EasyRiceUtils::writeTextFile(const QString &path, const QString &content) const
{
    // Ensure parent directory exists
    QFileInfo info(path);
    QDir dir = info.dir();
    if (!dir.exists()) {
        if (!dir.mkpath(".")) {
            return false;
        }
    }

    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        return false;
    }
    
    QTextStream out(&file);
    out << content;
    return true;
}

QString EasyRiceUtils::getEnv(const QString &name) const
{
    return QProcessEnvironment::systemEnvironment().value(name);
}

QString EasyRiceUtils::homePath() const
{
    return QDir::homePath();
}

QVariantList EasyRiceUtils::getApplications() const
{
    QVariantList list;
    QStringList paths = {
        "/usr/share/applications",
        QDir::homePath() + "/.local/share/applications"
    };

    QStringList processedFiles;

    for (const QString &dirPath : paths) {
        QDir dir(dirPath);
        if (!dir.exists()) continue;

        QDirIterator it(dirPath, QStringList() << "*.desktop", QDir::Files, QDirIterator::FollowSymlinks);
        while (it.hasNext()) {
            QString filePath = it.next();
            QString fileName = it.fileName();
            
            if (processedFiles.contains(fileName)) continue;
            processedFiles.append(fileName);

            QSettings settings(filePath, QSettings::IniFormat);
            settings.beginGroup("Desktop Entry");
            
            if (settings.value("NoDisplay", false).toBool()) {
                continue;
            }

            QString name = settings.value("Name").toString();
            QString exec = settings.value("Exec").toString();
            QString icon = settings.value("Icon").toString();
            
            if (name.isEmpty() || exec.isEmpty()) {
                continue;
            }

            // Clean Exec arguments
            exec.remove(QRegularExpression("%[uUfFdiInm]"));
            exec = exec.trimmed();

            QVariantMap app;
            app["name"] = name;
            app["exec"] = exec;
            app["icon"] = icon;
            list.append(app);
        }
    }

    return list;
}

QStringList EasyRiceUtils::getWallpapers(const QString &dirPath) const
{
    QDir dir(dirPath);
    if (!dir.exists()) {
        return QStringList();
    }
    
    QStringList filters = {"*.png", "*.jpg", "*.jpeg", "*.webp"};
    return dir.entryList(filters, QDir::Files, QDir::Name);
}

void EasyRiceUtils::launchProcess(const QString &command) const
{
    QProcess::startDetached("/bin/sh", QStringList() << "-c" << command);
}



