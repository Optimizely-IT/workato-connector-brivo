# Brivo Workato Connector

A custom Workato connector for integrating with the Brivo API, providing secure access control management through automated workflows.

## Overview

This connector enables seamless integration between Workato and Brivo's access control platform. It implements OAuth2 3-legged authorization flow as per Brivo API documentation and provides a foundation for building custom actions and triggers.

## Features

- **OAuth2 Authentication**: Secure 3-legged OAuth2 flow with automatic token refresh
- **API Key Support**: Additional API key authentication for enhanced security
- **Custom Actions**: Build custom HTTP requests with pre-configured authentication
- **Connection Testing**: Automatic validation of authentication and API connectivity
- **Error Handling**: Comprehensive error handling with detailed error messages

## Prerequisites

Before using this connector, you'll need:

1. **Brivo Account**: Active Brivo account with API access
2. **OAuth Application**: Registered OAuth application in your Brivo account
3. **API Credentials**:
   - Client ID
   - Client Secret
   - API Key

## Setup Instructions

### 1. Brivo OAuth Application Setup

1. Log in to your Brivo account
2. Navigate to your account settings
3. Create a new OAuth application
4. Set the redirect URI to: `https://www.workato.com/oauth/callback`
5. Note down your Client ID and Client Secret
6. Obtain your API Key from the API settings

### 2. Workato Configuration

1. Upload this connector to your Workato account
2. Create a new connection using the Brivo connector
3. Fill in the required fields:
   - **Client ID**: Your Brivo OAuth Client ID
   - **Client Secret**: Your Brivo OAuth Client Secret
   - **API Key**: Your Brivo API Key
4. Complete the OAuth authorization flow
5. Test the connection to verify setup

## Connection Fields

| Field | Required | Type | Description |
|-------|----------|------|-------------|
| Client ID | Yes | String | OAuth Client ID from your Brivo application |
| Client Secret | Yes | Password | OAuth Client Secret from your Brivo application |
| API Key | Yes | Password | API Key for additional authentication |

## Authentication Flow

This connector uses OAuth2 with the following endpoints:

- **Authorization URL**: `https://auth.brivo.com/oauth/authorize`
- **Token URL**: `https://auth.brivo.com/oauth/token`
- **Base API URL**: `https://api.brivo.com/`

The connector automatically handles:
- Token acquisition during initial authorization
- Token refresh when tokens expire (401/403 responses)
- Proper header formatting for API requests

## Usage

### Custom Actions

The connector supports custom HTTP actions, allowing you to:

1. Build custom API requests to any Brivo endpoint
2. Automatic authentication headers included
3. Full access to Brivo API functionality

### Error Handling

The connector provides detailed error messages for common scenarios:
- Authentication failures (401)
- Access forbidden (403)
- Bad requests (400)
- Network and connectivity issues

## Development

### Requirements

- Ruby (version compatible with Workato SDK)
- Bundler

### Setup

```bash
# Clone the repository
git clone <repository-url>
cd workato-connector-brivo

# Install dependencies
bundle install

# Run tests
bundle exec rspec
```

### Testing

The project includes RSpec for testing with additional gems:
- `vcr` - For recording HTTP interactions
- `webmock` - For stubbing HTTP requests
- `timecop` - For time manipulation in tests
- `byebug` - For debugging

### Project Structure

```
├── connector.rb          # Main connector implementation
├── Gemfile               # Ruby dependencies
├── settings.yaml.enc     # Encrypted settings (if any)
├── master.key           # Encryption key for settings
├── .rspec               # RSpec configuration
└── README.md            # This file
```

## API Documentation

For detailed information about available Brivo API endpoints and functionality, refer to:
- [Brivo API Documentation](https://developer.brivo.com/api-docs)

## Support

For issues related to:
- **Brivo API**: Contact Brivo support or refer to their documentation
- **Workato Platform**: Contact Workato support
- **This Connector**: Create an issue in this repository

## Security Notes

- Never commit your `master.key` file to version control
- Keep your Client Secret and API Key secure
- The connector automatically handles token refresh to maintain security
- All API communications use HTTPS

## License

[Add your license information here]

## Contributing

[Add contribution guidelines here]

## Changelog

### Version 1.0.0
- Initial release
- OAuth2 authentication implementation
- Basic connection testing
- Custom action support