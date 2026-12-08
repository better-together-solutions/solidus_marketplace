module Spree
  module Admin
    class SuppliersController < Spree::Admin::ResourceController
      before_action :set_address, only: [:update]
      before_action :build_address, only: [:edit, :new]

      private

      # Memoized: set_address removes the address before the base update runs.
      def permitted_resource_params
        @permitted_resource_params ||= params.fetch(:supplier, {}).permit(*permitted_supplier_params)
      end

      # Supplier admins can edit their own record, so money, activation and
      # membership stay with store admins.
      def permitted_supplier_params
        attributes = [:name, :url, :tax_id, :paypal_email,
                      { address_attributes: Spree::PermittedAttributes.address_attributes }]
        return attributes unless try_spree_current_user&.has_admin_role?

        [:commission_flat_rate, :commission_percentage, :active, :admin_ids_string] + attributes
      end

      def set_address
        address_attributes = permitted_resource_params.delete(:address_attributes)
        return if address_attributes.blank?

        @object.address = Spree::Address.immutable_merge(@object.address, address_attributes)
      end

      def build_address
        @object.address = Spree::Address.build_default unless @object.address.present?
      end

      def collection
        params[:q] ||= {}
        @search = Spree::Supplier.ransack(params[:q])
        @collection = @search.result.includes(:admins).page(params[:page]).
          per(Spree::Config[:orders_per_page])
      end

      def find_resource
        Spree::Supplier.friendly.find(params[:id])
      end

      def location_after_save
        spree.edit_admin_supplier_path(@object)
      end
    end
  end
end
