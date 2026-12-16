if Rails.env.development?
  User.create_with(password: "vaibmi-desarrollo", role: "admin")
      .find_or_create_by!(email: "autor@vaibmi.test")
end
