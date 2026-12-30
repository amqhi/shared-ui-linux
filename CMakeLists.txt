cmake_minimum_required(VERSION 3.16)

if (CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    project(shared_ui VERSION 0.1 LANGUAGES CXX)

    set(CMAKE_CXX_STANDARD_REQUIRED ON)

    find_package(Qt6 REQUIRED COMPONENTS Quick QuickShapes)
    qt_standard_project_setup(REQUIRES 6.10)
endif ()

set_source_files_properties(qml/IconType.qml qml/ItemStatus.qml qml/ItemType.qml PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(shared_ui
        STATIC
        URI Anemoneo
        OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/Anemoneo

        SOURCES
        src/anemoneo_theme_manager.h
        src/anemoneo_theme_manager.cpp

        QML_FILES
        qml/AnemoneoIconButton.qml
        qml/AnemoneoIconDropdownButton.qml
        qml/AnemoneoInput.qml
        qml/AnemoneoOutlinedButton.qml
        qml/AnemoneoSharedOverlay.qml
        qml/AnemoneoSolidButton.qml
        qml/AnemoneoSplitView.qml
        qml/AnemoneoTabSwitcher.qml
        qml/AnemoneoTextButton.qml
        qml/AnemoneoToast.qml
        qml/AnemoneoWindowControls.qml
        qml/AnemoneoOutlinedInput.qml
        qml/ItemsGridView.qml
        qml/LoginPageBase.qml
        qml/RegisterPageBase.qml
        qml/UsersWindow.qml
        qml/AnemoneoMenu.qml
        qml/AnemoneoMenuSeperator.qml
        qml/AnemoneoMenuItem.qml
        qml/AnemoneoContextMenu.qml
        qml/AnemoneoContextMenuSeperator.qml
        qml/AnemoneoContextMenuItem.qml
        qml/AnemoneoCircularProgressBar.qml
        qml/FolderIcon.qml
        qml/IconType.qml
        qml/ItemStatus.qml
        qml/ItemType.qml
        qml/ConfirmationWindow.qml
        qml/EditItemWindow.qml
        qml/Avatar.qml
        qml/AccountSettings.qml

        RESOURCES
        icons/img_file.png
        icons/img_pdf.png
        icons/img_text_file.png
        icons/img_word.png
)

target_include_directories(shared_ui PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/src)

target_link_libraries(shared_ui PRIVATE Qt6::Quick Qt6::QuickShapes)
