# frozen_string_literal: true

class CreateSpreeSupplierVariants < SolidusSupport::Migration[4.2]
  def change
    create_table :spree_supplier_variants do |t|
      t.belongs_to :supplier, index: true
      t.belongs_to :variant, index: true
      t.decimal :cost

      t.timestamps
    end

    # Migrates any pre-existing direct product->supplier assignment into the new
    # join table before dropping the column below. No-op on a fresh install where
    # spree_products.supplier_id was just added earlier in this same migration run;
    # only matters if this extension was previously installed with data present.
    Spree::Product.where.not(supplier_id: nil).each do |product|
      product.add_supplier! product.supplier_id
    end

    remove_column :spree_products, :supplier_id
  end
end
