
#pragma once

#include <QObject>
#include <QColor>
#include <QtGlobal>
#include <qqmlintegration.h>

class QJSEngine;
class QQmlEngine;

class AnemoneoThemeManager : public QObject
{
    Q_OBJECT
    QML_NAMED_ELEMENT(Theme)
    QML_SINGLETON

    Q_PROPERTY(QColor backgroundColor READ backgroundColor NOTIFY themeChanged)
    Q_PROPERTY(QColor surfaceColor READ surfaceColor NOTIFY themeChanged)
    Q_PROPERTY(QColor primaryColor READ primaryColor NOTIFY themeChanged)
    Q_PROPERTY(QColor secondaryColor READ secondaryColor NOTIFY themeChanged)

    Q_PROPERTY(QColor textColorPrimary READ textColorPrimary NOTIFY themeChanged)
    Q_PROPERTY(QColor textColorSecondary READ textColorSecondary NOTIFY themeChanged)
    Q_PROPERTY(QColor textColorHint READ textColorHint NOTIFY themeChanged)
    Q_PROPERTY(QColor onPrimaryColor READ onPrimaryColor NOTIFY themeChanged)

    Q_PROPERTY(QColor iconColor READ iconColor NOTIFY themeChanged)
    Q_PROPERTY(QColor iconButtonColor READ iconButtonColor NOTIFY themeChanged)
    Q_PROPERTY(QColor titleColor READ titleColor NOTIFY themeChanged)
    Q_PROPERTY(bool titleBold READ titleBold NOTIFY themeChanged)

    Q_PROPERTY(QColor dividerColor READ dividerColor NOTIFY themeChanged)

    Q_PROPERTY(QColor errorColor READ errorColor NOTIFY themeChanged)
    Q_PROPERTY(QColor successColor READ successColor NOTIFY themeChanged)

    Q_PROPERTY(QColor folderIconBackgroundColor READ folderIconBackgroundColor NOTIFY themeChanged)
    Q_PROPERTY(QColor folderIconFrontColor READ folderIconFrontColor NOTIFY themeChanged)

    Q_PROPERTY(QColor fabBackgroundColor READ fabBackgroundColor NOTIFY themeChanged)
    Q_PROPERTY(QColor fabIconColor READ fabIconColor NOTIFY themeChanged)
    Q_PROPERTY(bool fabShadow READ fabShadow NOTIFY themeChanged)

    Q_PROPERTY(bool isDark READ isDark NOTIFY themeChanged)

public:
    static AnemoneoThemeManager* instance();

    [[nodiscard]] QColor backgroundColor() const;
    [[nodiscard]] QColor surfaceColor() const;
    [[nodiscard]] QColor primaryColor() const;
    [[nodiscard]] QColor secondaryColor() const;

    [[nodiscard]] QColor textColorPrimary() const;
    [[nodiscard]] QColor textColorSecondary() const;
    [[nodiscard]] QColor textColorHint() const;
    [[nodiscard]] QColor onPrimaryColor() const;

    [[nodiscard]] QColor iconColor() const;
    [[nodiscard]] QColor iconButtonColor() const;
    [[nodiscard]] QColor titleColor() const;
    bool titleBold() const;

    [[nodiscard]] QColor dividerColor() const;

    [[nodiscard]] QColor errorColor() const;
    [[nodiscard]] QColor successColor() const;

    [[nodiscard]] QColor folderIconBackgroundColor() const;
    [[nodiscard]] QColor folderIconFrontColor() const;

    [[nodiscard]] QColor fabBackgroundColor() const;
    [[nodiscard]] QColor fabIconColor() const;
    bool fabShadow() const;

    bool isDark() const;

    static AnemoneoThemeManager* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    Q_INVOKABLE void setLightTheme();
    Q_INVOKABLE void setDarkTheme();

signals:
    void themeChanged();

private:
    explicit AnemoneoThemeManager(QObject* parent = nullptr);

    void applyTheme(bool dark);
    void applySystemColorScheme(Qt::ColorScheme scheme);

    QColor m_backgroundColor;
    QColor m_surfaceColor;
    QColor m_primaryColor;
    QColor m_secondaryColor;

    QColor m_textColorPrimary;
    QColor m_textColorSecondary;
    QColor m_textColorHint;
    QColor m_onPrimaryColor;

    QColor m_iconColor;
    QColor m_iconButtonColor;
    QColor m_titleColor;
    bool m_titleBold = false;

    QColor m_dividerColor;

    QColor m_errorColor;
    QColor m_successColor;

    QColor m_folderIconBackgroundColor;
    QColor m_folderIconFrontColor;

    QColor m_fabBackgroundColor;
    QColor m_fabIconColor;
    bool m_fabShadow = true;

    bool m_isDark = false;
};
