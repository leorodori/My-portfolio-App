module Users
  class RegistrationsController < Devise::RegistrationsController
    def create
      build_resource(sign_up_params)

      resource.save
      yield resource if block_given?

      if resource.persisted?
        if resource.active_for_authentication?
          set_flash_message! :notice, :signed_up
          sign_up(resource_name, resource)
          respond_with resource, location: after_sign_up_path_for(resource)
        else
          set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
          expire_data_after_sign_in!
          respond_with resource, location: after_inactive_sign_up_path_for(resource)
        end
      else
        clean_up_passwords resource
        set_minimum_password_length
        normalize_password_confirmation_error
        respond_with resource
      end
    end

    private

    def normalize_password_confirmation_error
      return unless resource.errors.of_kind?(:password_confirmation, :confirmation)

      resource.errors.delete(:password_confirmation)
      resource.errors.add(:base, "パスワードと確認用パスワードが一致しません")
    end
  end
end
