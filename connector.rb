# Brivo API Connector for Workato
# Implements OAuth2 3-legged authorization flow as per Brivo API documentation
require 'securerandom'

{
  title: 'Brivo Connector',

  connection: {
    fields: [
      {
        name: 'client_id',
        optional: false,
        hint: 'Find your Client ID in your Brivo account settings. Configure redirect URI as: https://www.workato.com/oauth/callback (as per Workato documentation).'
      },
      {
        name: 'client_secret',
        optional: false,
        control_type: 'password',
        hint: 'Find your Client Secret in your Brivo account settings. Keep it secure.'
      },
      {
        name: 'api_key',
        optional: false,
        control_type: 'password',
        hint: 'Enter your API Key for Brivo.'
      }
    ],
    authorization: {
      type: 'oauth2',
      authorization_url: lambda do |connection|
        params = {
          response_type: 'code',
          client_id: connection['client_id'],
          redirect_uri: 'https://www.workato.com/oauth/callback'
        }.to_param
        "https://auth.brivo.com/oauth/authorize?#{params}"
      end,
      acquire: lambda do |connection, auth_code, redirect_uri|
        credentials = Base64.strict_encode64("#{connection['client_id']}:#{connection['client_secret']}")
        
        response = post('https://auth.brivo.com/oauth/token').
          headers(
            "Authorization": "Basic #{credentials}",
            "api-key": connection['api_key'],
            "Content-Type": "application/x-www-form-urlencoded"
          ).
          payload(
            grant_type: 'authorization_code',
            code: auth_code,
            redirect_uri: redirect_uri
          ).
          request_format_www_form_urlencoded.
          after_error_response(/.*/) do |code, body, headers, message|
            error("OAuth token exchange failed (#{code}): #{body}")
          end

        {
          access_token: response['access_token'],
          refresh_token: response['refresh_token']
        }
      end,
      apply: lambda do |connection, access_token|
        headers(
          "Authorization": "Bearer #{access_token}",
          "api-key": connection['api_key']
        )
      end,
      refresh_on: [401, 403],
      refresh: lambda do |connection, refresh_token|
        credentials = Base64.strict_encode64("#{connection['client_id']}:#{connection['client_secret']}")
        
        response = post('https://auth.brivo.com/oauth/token').
          headers(
            "Authorization": "Basic #{credentials}",
            "api-key": connection['api_key'],
            "Content-Type": "application/x-www-form-urlencoded"
          ).
          payload(
            grant_type: 'refresh_token',
            refresh_token: refresh_token
          ).
          request_format_www_form_urlencoded.
          after_error_response(/.*/) do |code, body, headers, message|
            error("Token refresh failed (#{code}): #{body}")
          end
        
        {
          access_token: response['access_token'],
          refresh_token: response['refresh_token']
        }
      end
    },
    base_uri: lambda do
      'https://api.brivo.com/'
    end
  },

  test: lambda do |connection|
    # Test the connection by making a simple API call to verify authentication
    begin
      # Use a basic API endpoint to test the connection
      # According to Brivo API docs, we can try accessing account info or basic user data
      response = get('v1/api/accounts')
      
      if response.present?
        # Parse the response - this endpoint likely returns account info
        if response.is_a?(Hash)
          account_info = response['data'] || response
          account_name = account_info.dig(0, 'name') || 'Connected Account'
          account_id = account_info.dig(0, 'id') || 'Unknown'
          
          {
            connection_status: 'Success',
            account_name: account_name,
            account_id: account_id,
            message: 'Successfully connected to Brivo API'
          }
        elsif response.is_a?(Array) && response.any?
          account_info = response.first
          account_name = account_info['name'] || 'Connected Account'
          account_id = account_info['id'] || 'Unknown'
          
          {
            connection_status: 'Success',
            account_name: account_name,
            account_id: account_id,
            message: 'Successfully connected to Brivo API'
          }
        else
          {
            connection_status: 'Success',
            account_name: 'Connected Account',
            account_id: 'Unknown',
            message: 'Successfully connected to Brivo API'
          }
        end
      else
        error('Connection test failed: Empty response from Brivo API')
      end
    rescue Workato::Connector::Sdk::RequestFailedError => e
      # Handle Workato SDK request errors
      if e.message.include?('401')
        error('Connection test failed: Authentication required. Please complete the OAuth authorization process to connect to Brivo.')
      elsif e.message.include?('400')
        # Try to extract more details from the error
        error_details = e.message
        if e.respond_to?(:response) && e.response
          error_body = e.response.body rescue 'No response body available'
          error("Connection test failed: Bad request (400). Response: #{error_body}. Please verify your Client ID, Client Secret, and API Key are correct.")
        else
          error("Connection test failed: Bad request (400). #{error_details}. Please verify your Client ID, Client Secret, and API Key are correct.")
        end
      elsif e.message.include?('403')
        error('Connection test failed: Access forbidden. Please check your API permissions and ensure your API key is valid.')
      else
        error("Connection test failed: #{e.message}")
      end
    rescue RestClient::Unauthorized => e
      # Check if this is an OAuth issue
      error('Connection test failed: Authentication required. Please complete the OAuth authorization process to connect to Brivo.')
    rescue RestClient::BadRequest => e
      # Get more details about the 400 error
      error_body = e.response&.body || 'No response body'
      error_headers = e.response&.headers || {}
      error("Connection test failed: Bad request (400). Response body: #{error_body}. Please verify your Client ID, Client Secret, and API Key are correct.")
    rescue RestClient::Forbidden => e
      error('Connection test failed: Access forbidden. Please check your API permissions and ensure your API key is valid.')
    rescue => e
      error("Connection test failed: #{e.class}: #{e.message}")
    end
  end,

  actions: {

  },

  custom_action: true,

  custom_action_help: {
    learn_more_url: 'https://developer.brivo.com/api-docs',
    learn_more_text: 'Brivo API documentation',
    body: 'Build your own Brivo action with a HTTP request. The request will be authorized with your current connection using OAuth2 and your API key.'
  },

  triggers: {

  },

  methods: {

  },

  object_definitions: {

  },

  pick_lists: {

  }

}
