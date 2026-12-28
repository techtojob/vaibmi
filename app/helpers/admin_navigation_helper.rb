module AdminNavigationHelper
  NAV_LINK_BASE = "flex items-center min-h-11 rounded-full px-5 font-bold cursor-pointer hover:brightness-125 " \
    "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"

  def admin_nav_link_classes(active:)
    class_names(NAV_LINK_BASE, "bg-wine text-on-wine": active, "text-white": !active)
  end
end
