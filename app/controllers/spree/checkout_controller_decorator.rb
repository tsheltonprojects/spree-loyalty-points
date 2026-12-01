module Spree
  CheckoutController.class_eval do
    before_action :sufficient_loyalty_points, only: [:update], if: -> { params[:state] == 'payment' }

    private

      def sufficient_loyalty_points
        # Rails 5.1+: ActionController::Parameters is no longer a Hash (no #collect). The old code only ever
        # passed the payments_attributes entries to where(id: ...); the intent is the payment method ids.
        # The standard Spree form sends an array; spree-split-payments sends a hash keyed by payment method id.
        payments = params.dig(:order, :payments_attributes) || []
        payments = payments.values if payments.respond_to?(:values)
        payment_method_ids = payments.collect { |payment| payment[:payment_method_id].to_i }
        if Spree::PaymentMethod.loyalty_points_id_included?(payment_method_ids) && !@order.user.has_sufficient_loyalty_points?(@order)
          flash[:error] = Spree.t(:insufficient_loyalty_points)
          redirect_to spree.checkout_state_path(@order.state)
        end
      end
  end
end
