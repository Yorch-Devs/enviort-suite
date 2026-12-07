require 'rails_helper'

RSpec.describe UserPermissionsHelper, type: :helper do
  let(:user)          { instance_double(User) }
  let(:tenant_system) { instance_double(TenantSystem, accessible?: true) }

  before do
    def helper.current_user; end
    def helper.tenant_system; end

    allow(helper).to receive(:current_user).and_return(user)
    allow(helper).to receive(:tenant_system).and_return(tenant_system)
  end

  describe '#user_permission_readable' do
    {
      CUSTOMERS_READ          => 'Clientes',
      EXPENSES_READ           => 'Gastos',
      PRODUCTS_READ           => 'Productos',
      RECIPIENTS_READ         => 'Destinos',
      SHIPMENTS_READ          => 'Envios',
      TRIPS_READ              => 'Viajes',
      SHIPPING_LABELS_READ    => 'Guias de rastreo',
      PACKAGES_STATUSES_READ  => 'Estatus de paquetes',
      REPORTS_READ            => 'Reportes'
    }.each do |permission_name, expected_text|
      it "returns '#{expected_text}' for #{permission_name}" do
        user_permission = build_stubbed(:user_permission, name: permission_name)
        expect(helper.user_permission_readable(user_permission)).to eq(expected_text)
      end
    end

    it 'returns nil for an unknown permission' do
      user_permission = build_stubbed(:user_permission, name: 'not.a_real_permission')
      expect(helper.user_permission_readable(user_permission)).to be_nil
    end
  end

  describe '#show_catalog_menu?' do
    before do
      allow(user).to receive(:can?).with(CUSTOMERS_READ).and_return(false)
      allow(user).to receive(:can?).with(PRODUCTS_READ).and_return(false)
      allow(user).to receive(:can?).with(RECIPIENTS_READ).and_return(false)
    end

    it 'returns true if the user can read customers' do
      allow(user).to receive(:can?).with(CUSTOMERS_READ).and_return(true)

      expect(helper.show_catalog_menu?).to be_truthy
    end

    it 'returns false when the user cannot read any of them' do
      expect(helper.show_catalog_menu?).to be_falsey
    end

    it 'returns false when the system is not accessible' do
      allow(user).to receive(:can?).with(CUSTOMERS_READ).and_return(true)
      allow(tenant_system).to receive(:accessible?).and_return(false)

      expect(helper.show_catalog_menu?).to be_falsey
    end
  end

  describe '#show_finance_menu?' do
    before do
      allow(user).to receive(:can?).with(EXPENSES_READ).and_return(false)
      allow(user).to receive(:can?).with(REPORTS_READ).and_return(false)
    end

    it 'returns true if the user can read expenses' do
      allow(user).to receive(:can?).with(EXPENSES_READ).and_return(true)

      expect(helper.show_finance_menu?).to be_truthy
    end

    it 'returns false when the user cannot read either' do
      expect(helper.show_finance_menu?).to be_falsey
    end

    it 'returns false when the system is not accessible' do
      allow(user).to receive(:can?).with(EXPENSES_READ).and_return(true)
      allow(tenant_system).to receive(:accessible?).and_return(false)

      expect(helper.show_finance_menu?).to be_falsey
    end
  end

  describe 'individual permission link helpers' do
    {
      show_customers_link?: CUSTOMERS_READ,
      show_expenses_link?: EXPENSES_READ,
      show_products_link?: PRODUCTS_READ,
      show_recipients_link?: RECIPIENTS_READ,
      show_shipments_link?: SHIPMENTS_READ,
      show_trips_link?: TRIPS_READ,
      show_shipping_labels_link?: SHIPPING_LABELS_READ,
      show_packages_statuses_link?: PACKAGES_STATUSES_READ,
      show_reports_link?: REPORTS_READ
    }.each do |method_name, permission|
      describe "##{method_name}" do
        it 'returns true when the user has the permission' do
          allow(user).to receive(:can?).with(permission).and_return(true)
          expect(helper.public_send(method_name)).to be_truthy
        end

        it 'returns false when the user does not have the permission' do
          allow(user).to receive(:can?).with(permission).and_return(false)
          expect(helper.public_send(method_name)).to be_falsey
        end

        it 'returns false when the system is not accessible' do
          allow(user).to receive(:can?).with(permission).and_return(true)
          allow(tenant_system).to receive(:accessible?).and_return(false)
          expect(helper.public_send(method_name)).to be_falsey
        end
      end
    end
  end

  describe 'permission constant wrappers' do
    {
      permission_customers_read: CUSTOMERS_READ,
      permission_expenses_read: EXPENSES_READ,
      permission_products_read: PRODUCTS_READ,
      permission_recipients_read: RECIPIENTS_READ,
      permission_shipments_read: SHIPMENTS_READ,
      permission_trips_read: TRIPS_READ,
      permission_shipping_labels_read: SHIPPING_LABELS_READ,
      permission_packages_statuses_read: PACKAGES_STATUSES_READ,
      permission_reports_read: REPORTS_READ
    }.each do |method_name, expected_constant|
      describe "##{method_name}" do
        it "returns #{expected_constant}" do
          expect(helper.public_send(method_name)).to eq(expected_constant)
        end
      end
    end
  end

  describe '#total_permissions_available' do
    it 'returns the size of ALL_PERMISSIONS' do
      expect(helper.total_permissions_available).to eq(ALL_PERMISSIONS.size)
    end
  end
end
