module ButtonHelper
  BUTTON_BASE = "inline-flex items-center justify-center min-h-11 rounded-full font-bold cursor-pointer " \
    "hover:brightness-125 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"

  BUTTON_VARIANTS = {
    primary: "bg-wine text-on-wine",
    secondary: "bg-plum text-white",
    dark: "bg-black text-white",
    plain: "text-white"
  }.freeze

  BUTTON_SIZES = {
    normal: "px-6 py-3",
    small: "px-4 py-2 text-sm"
  }.freeze

  def button_classes(variant: :secondary, size: :normal)
    class_names(BUTTON_BASE, BUTTON_VARIANTS.fetch(variant), BUTTON_SIZES.fetch(size))
  end
end
