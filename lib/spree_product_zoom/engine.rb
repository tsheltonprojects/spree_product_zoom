module Spree::ProductZoom; end

module SpreeProductZoom
  class Engine < Rails::Engine
    require 'spree/core'
    isolate_namespace Spree
    engine_name 'spree_product_zoom'

    config.autoload_paths += %W(#{config.root}/lib)

    # Rails 7 (Zeitwerk): models are referenced during boot, so make them autoloadable early.
    config.autoload_once_paths += %W(#{config.root}/app/models)

    # use rspec for tests
    config.generators do |g|
      g.test_framework :rspec
    end

    initializer :assets do |config|
      Rails.application.config.assets.precompile += %w( store/fancybox_*.* store/blank.gif )
    end

    initializer("spree.product_zoom.preferences", 
                :after => "spree.environment",
                :before => :load_config_initializers) do |app|
      require_relative '../../app/models/spree/product_zoom_configuration'
      Spree::ProductZoom::Config = Spree::ProductZoomConfiguration.new
    end

    def self.activate
      Dir.glob(File.join(File.dirname(__FILE__), '../../app/**/*_decorator*.rb')) do |c|
        Rails.configuration.cache_classes ? require(c) : load(c)
      end
    end

    config.to_prepare &method(:activate).to_proc
  end
end
