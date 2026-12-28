module AuthHelper
  AUTH_LINK = "underline underline-offset-4 rounded-sm hover:brightness-125 " \
    "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-black"

  def auth_link_classes = AUTH_LINK

  def auth_submit_classes = class_names(button_classes(variant: :primary), "w-full")
end
