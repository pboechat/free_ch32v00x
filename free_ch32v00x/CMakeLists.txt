cmake_minimum_required(VERSION 3.22)

project(free_ch32v00x
        VERSION 0.0.1
        DESCRIPTION "Free CH32V00x Library"
        LANGUAGES C ASM)

add_library(${PROJECT_NAME})

target_sources(${PROJECT_NAME}
    PRIVATE
        src/User/system_ch32v00x.c
		src/User/ch32v00x_it.c
		src/Debug/debug.c
		src/Peripheral/ch32v00x_adc.c
		src/Peripheral/ch32v00x_rcc.c
		src/Peripheral/ch32v00x_gpio.c
		src/Peripheral/ch32v00x_exti.c
		src/Peripheral/ch32v00x_misc.c
		src/Peripheral/ch32v00x_dbgmcu.c
		src/Peripheral/ch32v00x_dma.c
		src/Peripheral/ch32v00x_flash.c
		src/Peripheral/ch32v00x_pwr.c
		src/Peripheral/ch32v00x_tim.c
		src/Peripheral/ch32v00x_i2c.c
		src/Peripheral/ch32v00x_opa.c
		src/Peripheral/ch32v00x_iwdg.c
		src/Peripheral/ch32v00x_usart.c
		src/Peripheral/ch32v00x_wwdg.c
		src/Peripheral/ch32v00x_spi.c
		src/Core/core_riscv.c
        startup/startup.S
)

target_include_directories(${PROJECT_NAME}
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:include>
)

target_compile_features(${PROJECT_NAME} PUBLIC c_std_11)
target_compile_options(${PROJECT_NAME} PRIVATE -Wall -Wextra -Wpedantic -Werror)
target_link_libraries(${PROJECT_NAME} 
    INTERFACE 
        "-Wl,--start-group"
        c
        gcc
        "-Wl,--end-group"
)

include(GNUInstallDirs)

install(TARGETS ${PROJECT_NAME}
        EXPORT ${PROJECT_NAME}Targets
        ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
        LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
        INCLUDES DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})

install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})

include(CMakePackageConfigHelpers)

write_basic_package_version_file(
    ${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake
    VERSION ${PROJECT_VERSION}
    COMPATIBILITY SameMajorVersion
)

configure_package_config_file(
    ${CMAKE_SOURCE_DIR}/cmake/Config.cmake.in
    ${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}Config.cmake
    INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/${PROJECT_NAME}
)

install(EXPORT ${PROJECT_NAME}Targets
        FILE ${PROJECT_NAME}Targets.cmake
        NAMESPACE ${PROJECT_NAME}::
        DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/${PROJECT_NAME})

install(FILES
        ${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}Config.cmake
        ${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake
        DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/${PROJECT_NAME})

# if(CMAKE_PROJECT_NAME STREQUAL PROJECT_NAME)
#     include(CTest)
#     add_subdirectory(test)
# endif()
