module SpreeLoyaltyPoints
  class Engine < Rails::Engine
    require 'spree/core'
    isolate_namespace Spree
    engine_name 'spree_loyalty_points'

    config.autoload_paths += %W(#{config.root}/lib)

    # Rails 7 (Zeitwerk): the payment_methods initializer below references a model
    # during boot, so make app/models autoloadable from the start.
    config.autoload_once_paths += %W(#{config.root}/app/models #{config.root}/app/models/concerns)

    # use rspec for tests
    config.generators do |g|
      g.test_framework :rspec
    end

    def self.activate
      Dir.glob(File.join(File.dirname(__FILE__), '../../app/**/*_decorator*.rb')) do |c|
        Rails.configuration.cache_classes ? require(c) : load(c)
      end
    end

    initializer "spree.register.payment_methods" do |app|
      app.config.spree.payment_methods << Spree::PaymentMethod::LoyaltyPoints
    end

    config.to_prepare &method(:activate).to_proc
  end
end
