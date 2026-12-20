
#include "anemoneo_theme_manager.h"

#include <QCoreApplication>
#include <QGuiApplication>
#include <QJSEngine>
#include <QStyleHints>

AnemoneoThemeManager::AnemoneoThemeManager(QObject* parent)
    : QObject(parent)
{
    if (auto* app = qobject_cast<QGuiApplication*>(QCoreApplication::instance())) {
        applyTheme(app->styleHints()->colorScheme() == Qt::ColorScheme::Dark);
        connect(app->styleHints(), &QStyleHints::colorSchemeChanged,
                this, &AnemoneoThemeManager::applySystemColorScheme);
    } else {
        applyTheme(false);
    }
}

AnemoneoThemeManager* AnemoneoThemeManager::instance()
{
    static AnemoneoThemeManager manager;
    return &manager;
}

AnemoneoThemeManager* AnemoneoThemeManager::create(QQmlEngine*, QJSEngine*)
{
    auto* theme = instance();
    QJSEngine::setObjectOwnership(theme, QJSEngine::CppOwnership);
    return theme;
}

void AnemoneoThemeManager::applySystemColorScheme(Qt::ColorScheme scheme)
{
    applyTheme(scheme == Qt::ColorScheme::Dark);
}

void AnemoneoThemeManager::applyTheme(bool dark)
{
    m_isDark = dark;

    if (dark) {
        m_backgroundColor = QColor("#121212");
        m_surfaceColor = QColor("#1E1E1E");
        m_primaryColor = QColor("#90CAF9");
        m_secondaryColor = QColor("#03DAC6");

        m_textColorPrimary = QColor("#EEEEEE");
        m_textColorSecondary = QColor("#AAAAAA");
        m_textColorHint = QColor("#666666");
        m_onPrimaryColor = QColor("#000000");

        m_iconColor = QColor("#999999");
        m_iconButtonColor = QColor("#999999");
        m_titleColor = QColor("#EEEEEE");
        m_titleBold = false;

        m_dividerColor = QColor("#2C2C2C");

        m_errorColor = QColor("#CF6679");
        m_successColor = QColor("#81C784");

        m_folderIconBackgroundColor = QColor("#4AA9FF");
        m_folderIconFrontColor = QColor("#7FC3FE");

        m_fabBackgroundColor = QColor("#EFEFEF");
        m_fabIconColor = QColor("#2196F3");
        m_fabShadow = true;
    } else {
        m_backgroundColor = QColor("#FFFFFF");
        m_surfaceColor = QColor("#F8F9FA");
        m_primaryColor = QColor("#2196F3");
        m_secondaryColor = QColor("#03DAC6");

        m_textColorPrimary = QColor("#212121");
        m_textColorSecondary = QColor("#757575");
        m_textColorHint = QColor("#BDBDBD");
        m_onPrimaryColor = QColor("#FFFFFF");

        m_iconColor = QColor("#999999");
        m_iconButtonColor = QColor("#999999");
        m_titleColor = QColor("#212121");
        m_titleBold = false;

        m_dividerColor = QColor("#EEEEEE");

        m_errorColor = QColor("#B00020");
        m_successColor = QColor("#4CAF50");

        m_folderIconBackgroundColor = QColor("#4AA9FF");
        m_folderIconFrontColor = QColor("#7FC3FE");

        m_fabBackgroundColor = QColor("#FFFFFF");
        m_fabIconColor = QColor("#2196F3");
        m_fabShadow = true;
    }

    emit themeChanged();
}

void AnemoneoThemeManager::setLightTheme()
{
    applyTheme(false);
}

void AnemoneoThemeManager::setDarkTheme()
{
    applyTheme(true);
}

QColor AnemoneoThemeManager::backgroundColor() const { return m_backgroundColor; }
QColor AnemoneoThemeManager::surfaceColor() const { return m_surfaceColor; }
QColor AnemoneoThemeManager::primaryColor() const { return m_primaryColor; }
QColor AnemoneoThemeManager::secondaryColor() const { return m_secondaryColor; }

QColor AnemoneoThemeManager::textColorPrimary() const { return m_textColorPrimary; }
QColor AnemoneoThemeManager::textColorSecondary() const { return m_textColorSecondary; }
QColor AnemoneoThemeManager::textColorHint() const { return m_textColorHint; }
QColor AnemoneoThemeManager::onPrimaryColor() const { return m_onPrimaryColor; }

QColor AnemoneoThemeManager::iconColor() const { return m_iconColor; }
QColor AnemoneoThemeManager::iconButtonColor() const { return m_iconButtonColor; }
QColor AnemoneoThemeManager::titleColor() const { return m_titleColor; }
bool AnemoneoThemeManager::titleBold() const { return m_titleBold; }

QColor AnemoneoThemeManager::dividerColor() const { return m_dividerColor; }

QColor AnemoneoThemeManager::errorColor() const { return m_errorColor; }
QColor AnemoneoThemeManager::successColor() const { return m_successColor; }

QColor AnemoneoThemeManager::folderIconBackgroundColor() const { return m_folderIconBackgroundColor; }
QColor AnemoneoThemeManager::folderIconFrontColor() const { return m_folderIconFrontColor; }

QColor AnemoneoThemeManager::fabBackgroundColor() const { return m_fabBackgroundColor; }
QColor AnemoneoThemeManager::fabIconColor() const { return m_fabIconColor; }
bool AnemoneoThemeManager::fabShadow() const { return m_fabShadow; }

bool AnemoneoThemeManager::isDark() const { return m_isDark; }
