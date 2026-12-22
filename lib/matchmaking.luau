local web = require './web'

-- defs
-- https://create.roblox.com/docs/matchmaking/customize-matchmaking
export type data_type = 'Bool' | 'Number' | 'String'
export type attribute_value = { type: data_type, boolValue: boolean?, numericValue: number?, stringValue: string? }
export type attribute_reference = { id: string }

export type data_store_location = { dataStoreName: string, scope: string?, keyTemplate: string, valuePath: string? }
export type attribute_location = { locationCase: 'DataStoreLocation', dataStoreLocation: data_store_location }

export type player_attribute_data = {
	id: string,
	universeId: number,
	name: string,
	dataType: data_type,
	defaultValue: attribute_value?,
	attributeValueLocation: attribute_location,
	createdTime: string,
	updatedTime: string,
}
export type player_attribute_creation = {
	universeId: number,
	name: string,
	dataType: data_type,
	defaultValue: attribute_value?,
	attributeValueLocation: attribute_location,
}
export type player_attribute_patch = {
	attributeId: string,
	defaultValue: attribute_value?,
	attributeValueLocation: attribute_location?,
}
export type player_attribute_response = { playerAttributeDefinition: player_attribute_data }
export type player_attributes_list = { playerAttributeSchema: { player_attribute_data }? }

export type server_attribute_default = {
	sourceCase: 'Constant' | 'PlayerAttributeReference',
	constant: attribute_value?,
	playerAttributeReference: attribute_reference?,
}
export type server_attribute_data = {
	id: string,
	universeId: number,
	name: string,
	dataType: data_type,
	defaultValue: server_attribute_default?,
	createdTime: string,
	updatedTime: string,
}
export type server_attribute_creation = {
	universeId: number,
	name: string,
	dataType: data_type,
	defaultValue: server_attribute_default,
}
export type server_attribute_patch = { attributeId: string, defaultValue: server_attribute_default }
-- named after the player ones by the api
export type server_attribute_response = { playerAttributeDefinition: server_attribute_data }
export type server_attributes_list = { serverAttributeSchema: { server_attribute_data }? }

export type categorical_comparison = 'EqualityToPlayer' | 'EqualityToConstant'
export type numerical_comparison = 'AbsoluteDifferentToPlayer' | 'AbsoluteDifferentToConstant'

-- only the configuration matching `customSignalType` is set
export type signal_data = {
	name: string,
	weight: number?, -- ignored on writes: set it with the configuration's `customSignalWeights`
	description: string?,
	customSignalType: 'PlayerCategorical' | 'ServerCategorical' | 'PlayerNumerical' | 'ServerNumerical',
	playerCategoricalSignalConfiguration: {
		playerAttribute: attribute_reference,
		curveType: 'PositiveLinear' | 'NegativeLinear',
	}?,
	serverCategoricalSignalConfiguration: {
		serverAttribute: attribute_reference,
		comparisonType: categorical_comparison,
		playerAttribute: attribute_reference?,
		constantValue: string?,
	}?,
	playerNumericalSignalConfiguration: {
		playerAttribute: attribute_reference,
		aggregation: { aggregationFunction: 'Average' | 'Median' | 'Sum' },
		comparisonType: numerical_comparison,
		maxRelevantDifference: number?,
		constantValue: number?,
	}?,
	serverNumericalSignalConfiguration: {
		serverAttribute: attribute_reference,
		comparisonType: numerical_comparison,
		maxRelevantDifference: number?,
		playerAttribute: attribute_reference?,
		constantValue: number?,
	}?,
}
export type signal_body = { scoringConfigurationId: string, signalConfiguration: signal_data }

export type weights = { [string]: number }
export type configuration_data = {
	id: string,
	name: string,
	signalWeights: { [string]: { weight: number, signalType: string } },
	customSignals: { [string]: signal_data },
	createdTime: string,
	updatedTime: string,
}
export type configuration_creation = {
	universeId: number,
	name: string,
	matchmakingSignalWeights: weights?,
	customSignalWeights: weights?,
	template: ('NotApplicable' | 'UseDefault')?,
}
export type configuration_patch = {
	scoringConfigurationId: string,
	name: string?,
	matchmakingSignalWeights: weights?,
	customSignalWeights: weights?,
}
export type configuration_response = { scoringConfiguration: configuration_data }
export type configurations_list = { scoringConfigurations: { configuration_data } }
export type default_weights = { weights: weights }

export type place_body = { placeId: number, scoringConfigurationId: string }
export type places_list = { placeScoringConfigurations: { [string]: configuration_data } } -- keyed by place id

-- the api only takes ids; `universe_id` tells which universe they belong to even when the url doesnt use it
local UNIVERSE = table.freeze { universe_id = 0 }
local PLACE = table.freeze { universe_id = 0, place_id = 0 }
local ATTRIBUTE = table.freeze { universe_id = 0, attribute_id = '' }
local CONFIGURATION = table.freeze { universe_id = 0, configuration_id = '' }
local SIGNAL = table.freeze { universe_id = 0, configuration_id = '', signal_name = '' }
type universe_path = typeof(UNIVERSE)
type place_path = typeof(PLACE)
type attribute_path = typeof(ATTRIBUTE)
type configuration_path = typeof(CONFIGURATION)
type signal_path = typeof(SIGNAL)

local READ: web.auth_spec = {
	apikey = { scope = { ['universe.matchmaking-configuration:read'] = true } },
	cookie = {},
}
local WRITE: web.auth_spec = {
	apikey = { scope = { ['universe.matchmaking-configuration:write'] = true } },
	cookie = {},
}
local RATELIMIT: web.ratelimit = { apikey = 100 }

local MATCHMAKING = 'https://apis.roblox.com/matchmaking-api/v1/matchmaking'

-- module
return table.freeze {
	list_player_attributes = web.endpoint<<universe_path, nil, nil, player_attributes_list>> {
		base = `{MATCHMAKING}/player-attributes/\{universe_id}`,
		method = 'GET',
		auth = READ,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
	},

	create_player_attribute = web.endpoint<<universe_path, nil, player_attribute_creation, player_attribute_response>> {
		base = `{MATCHMAKING}/player-attribute`,
		method = 'POST',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
		content_type = 'application/json',
	},

	update_player_attribute = web.endpoint<<attribute_path, nil, player_attribute_patch, player_attribute_response>> {
		base = `{MATCHMAKING}/player-attribute/\{attribute_id}`,
		method = 'PATCH',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = ATTRIBUTE,
		content_type = 'application/json',
	},

	list_server_attributes = web.endpoint<<universe_path, nil, nil, server_attributes_list>> {
		base = `{MATCHMAKING}/server-attributes/\{universe_id}`,
		method = 'GET',
		auth = READ,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
	},

	create_server_attribute = web.endpoint<<universe_path, nil, server_attribute_creation, server_attribute_response>> {
		base = `{MATCHMAKING}/server-attribute`,
		method = 'POST',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
		content_type = 'application/json',
	},

	update_server_attribute = web.endpoint<<attribute_path, nil, server_attribute_patch, server_attribute_response>> {
		base = `{MATCHMAKING}/server-attribute/\{attribute_id}`,
		method = 'PATCH',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = ATTRIBUTE,
		content_type = 'application/json',
	},

	get_default_weights = web.endpoint<<universe_path, nil, nil, default_weights>> {
		base = `{MATCHMAKING}/scoring-configuration/default-weights`,
		method = 'GET',
		auth = READ,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
	},

	list_configurations = web.endpoint<<universe_path, nil, nil, configurations_list>> {
		base = `{MATCHMAKING}/scoring-configurations/\{universe_id}`,
		method = 'GET',
		auth = READ,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
	},

	create_configuration = web.endpoint<<universe_path, nil, configuration_creation, configuration_response>> {
		base = `{MATCHMAKING}/scoring-configuration`,
		method = 'POST',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
		content_type = 'application/json',
	},

	update_configuration = web.endpoint<<configuration_path, nil, configuration_patch, configuration_response>> {
		base = `{MATCHMAKING}/scoring-configuration/\{configuration_id}`,
		method = 'PATCH',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = CONFIGURATION,
		content_type = 'application/json',
	},

	create_signal = web.endpoint<<configuration_path, nil, signal_body, configuration_response>> {
		base = `{MATCHMAKING}/scoring-configuration/\{configuration_id}/signals`,
		method = 'POST',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = CONFIGURATION,
		content_type = 'application/json',
	},

	-- `signal_name` goes to the url as is, `web.encode` it
	update_signal = web.endpoint<<signal_path, nil, signal_body, configuration_response>> {
		base = `{MATCHMAKING}/scoring-configuration/\{configuration_id}/signals/\{signal_name}`,
		method = 'PATCH',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = SIGNAL,
		content_type = 'application/json',
	},

	-- only places with a custom configuration
	list_places = web.endpoint<<universe_path, nil, nil, places_list>> {
		base = `{MATCHMAKING}/scoring-configurations/\{universe_id}/places`,
		method = 'GET',
		auth = READ,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
	},

	set_place = web.endpoint<<universe_path, nil, place_body, configuration_response>> {
		base = `{MATCHMAKING}/scoring-configuration/place`,
		method = 'POST',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = UNIVERSE,
		content_type = 'application/json',
	},

	-- back to roblox's default configuration
	reset_place = web.endpoint<<place_path, nil, nil, nil>> {
		base = `{MATCHMAKING}/scoring-configuration/place/\{place_id}`,
		method = 'DELETE',
		auth = WRITE,
		ratelimit = RATELIMIT,
		path = PLACE,
	},
}
