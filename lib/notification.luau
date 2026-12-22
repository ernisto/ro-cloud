local web = require './web'

-- defs
-- notification strings: the messages `messageId` refers to in `user.send_notification`
export type string_data = { id: string, name: string, content: string }
export type string_creation = { universeId: number, name: string, content: string }
export type string_patch = { id: string, name: string?, content: string? }
export type string_create_response = { id: string }
export type strings_page = {
	notificationStringConfigs: { string_data }?,
	previousPageCursor: string?,
	nextPageCursor: string?,
}

-- no url takes `universe_id`; api key scopes restricted to a universe are refused
local UNIVERSE = table.freeze { universe_id = 0 }
local ID = table.freeze { Id = '' }
local PAGE = table.freeze { UniverseId = 0, Count = 0 :: number?, Cursor = '' :: string? }
type universe_path = typeof(UNIVERSE)
type id_query = typeof(ID)
export type page_query = typeof(PAGE)

local READ: web.auth_spec = { apikey = { scope = { ['universe.notification-string:read'] = true } }, cookie = {} }
local WRITE: web.auth_spec = { apikey = { scope = { ['universe.notification-string:write'] = true } }, cookie = {} }

local CONFIGURATION = 'https://apis.roblox.com/notifications/v1/developer-configuration'

-- module
return table.freeze {
	list = web.endpoint<<universe_path, page_query, nil, strings_page>> {
		base = `{CONFIGURATION}/experience-notifications-list`,
		method = 'GET',
		auth = READ,
		ratelimit = { apikey = 200 },
		path = UNIVERSE,
		query = PAGE,
	},

	get = web.endpoint<<universe_path, id_query, nil, string_data>> {
		base = `{CONFIGURATION}/experience-notification`,
		method = 'GET',
		auth = READ,
		ratelimit = { apikey = 1200 },
		path = UNIVERSE,
		query = ID,
	},

	create = web.endpoint<<universe_path, nil, string_creation, string_create_response>> {
		base = `{CONFIGURATION}/create-notification`,
		method = 'POST',
		auth = WRITE,
		ratelimit = { apikey = 100 },
		path = UNIVERSE,
		content_type = 'application/json',
	},

	update = web.endpoint<<universe_path, nil, string_patch, nil>> {
		base = `{CONFIGURATION}/update-notification`,
		method = 'POST',
		auth = WRITE,
		ratelimit = { apikey = 100 },
		path = UNIVERSE,
		content_type = 'application/json',
	},
}
