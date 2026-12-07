require 'rails_helper'

RSpec.describe AdminForms::Users::CreateUser, type: :form do
  let(:name)  { 'John Doe' }
  let(:email) { 'john.doe@example.com' }
  let(:options) { { name:, email: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:name) }
    it { is_expected.to respond_to(:email) }
    it { is_expected.to respond_to(:user) }
    it { is_expected.to respond_to(:products_permissions) }
    it { is_expected.to respond_to(:customers_permissions) }
    it { is_expected.to respond_to(:recipients_permissions) }
    it { is_expected.to respond_to(:shipments_permissions) }
    it { is_expected.to respond_to(:trips_permissions) }
    it { is_expected.to respond_to(:expenses_permissions) }
    it { is_expected.to respond_to(:shipping_labels_permissions) }
    it { is_expected.to respond_to(:packages_statuses_permissions) }
    it { is_expected.to respond_to(:reports_permissions) }
  end

  describe 'default values' do
    it 'defaults products_permissions to false' do
      expect(klazz.products_permissions).to be_falsey
    end

    it 'defaults customers_permissions to false' do
      expect(klazz.customers_permissions).to be_falsey
    end

    it 'defaults recipients_permissions to false' do
      expect(klazz.recipients_permissions).to be_falsey
    end

    it 'defaults shipments_permissions to false' do
      expect(klazz.shipments_permissions).to be_falsey
    end

    it 'defaults trips_permissions to false' do
      expect(klazz.trips_permissions).to be_falsey
    end

    it 'defaults expenses_permissions to false' do
      expect(klazz.expenses_permissions).to be_falsey
    end

    it 'defaults shipping_labels_permissions to false' do
      expect(klazz.shipping_labels_permissions).to be_falsey
    end

    it 'defaults packages_statuses_permissions to false' do
      expect(klazz.packages_statuses_permissions).to be_falsey
    end

    it 'defaults reports_permissions to false' do
      expect(klazz.reports_permissions).to be_falsey
    end
  end

  describe 'validations' do
    it 'validates presence of name' do
      klazz.name = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of email' do
      klazz.email = nil
      expect(klazz.valid?).to be_falsey
    end

    context 'when email already exists' do
      before { create(:user, email:) }

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds email_exists error' do
        klazz.valid?
        expect(klazz.errors[:email]).to include('ya esta registrado')
      end
    end
  end

  describe '#save' do
    it 'returns false if invalid' do
      klazz.name = nil
      expect(klazz.save).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.save).to be_truthy
    end

    it 'creates a new user' do
      expect { klazz.save }.to change(User, :count).by(1)
    end

    it 'sets the user with the given name' do
      klazz.save
      expect(klazz.user.name).to eq(name)
    end

    it 'sets the user with the given email' do
      klazz.save
      expect(klazz.user.email).to eq(email)
    end

    it 'sets the user role as employee' do
      klazz.save
      expect(klazz.user.role).to eq('employee')
    end

    context 'when no permissions are given' do
      it 'does not create any user_permissions' do
        expect { klazz.save }.not_to change(UserPermission, :count)
      end
    end

    context 'when only one permission is given' do
      let(:options) { { name:, email:, products_permissions: true } }

      it 'creates only that permission' do
        klazz.save
        expect(klazz.user.user_permissions.count).to eq(1)
      end

      it 'creates the products permission' do
        klazz.save
        expect(klazz.user.user_permissions.pluck(:name)).to include('products.read')
      end
    end

    context 'when several permissions are given' do
      let(:options) do
        {
          name:, email:,
          products_permissions: true,
          customers_permissions: true,
          trips_permissions: true
        }
      end

      it 'creates only the given permissions' do
        klazz.save
        expect(klazz.user.user_permissions.count).to eq(3)
      end

      it 'creates the products permission' do
        klazz.save
        expect(klazz.user.user_permissions.pluck(:name)).to include('products.read')
      end

      it 'creates the customers permission' do
        klazz.save
        expect(klazz.user.user_permissions.pluck(:name)).to include('customers.read')
      end

      it 'creates the trips permission' do
        klazz.save
        expect(klazz.user.user_permissions.pluck(:name)).to include('trips.read')
      end

      it 'does not create the recipients permission' do
        klazz.save
        expect(klazz.user.user_permissions.pluck(:name)).not_to include('recipients_read')
      end
    end

    context 'when all permissions are given' do
      let(:options) do
        {
          name:, email:,
          products_permissions: true,
          customers_permissions: true,
          recipients_permissions: true,
          shipments_permissions: true,
          trips_permissions: true,
          expenses_permissions: true,
          shipping_labels_permissions: true,
          packages_statuses_permissions: true,
          reports_permissions: true
        }
      end

      it 'creates all nine permissions' do
        klazz.save
        expect(klazz.user.user_permissions.count).to eq(9)
      end

      it 'creates every permission name' do
        klazz.save
        permission_names = klazz.user.user_permissions.pluck(:name)
        expect(permission_names).to include(
          'products.read',
          'customers.read',
          'recipients.read',
          'shipments.read',
          'trips.read',
          'expenses.read',
          'shipping_labels.read',
          'packages_statuses.read',
          'reports.read'
        )
      end
    end
  end
end
