#include "lux_single_instance.hpp"

#include <string>

namespace lux {

SingleInstanceSpec SingleInstanceSpec::for_brand(AppBrand brand) {
    const std::string slug(brand_slug(brand));
    SingleInstanceSpec spec{};
    spec.brand = brand;
    spec.mutex_name = "Local\\LuxUI." + slug + ".SingleInstance";
    spec.window_class_name = "LuxUI." + slug + ".MainWindow";
    spec.wake_message_name = "LuxUI." + slug + ".WakeMainWindow";
    return spec;
}

} // namespace lux
