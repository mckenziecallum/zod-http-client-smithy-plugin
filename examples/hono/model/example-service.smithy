$version: "2"
namespace com.example.hono

use aws.protocols#restJson1

@restJson1
service ExampleService {
    version: "1.0"
    operations: [GetItem, Upload, GetContent, InspectBindings, CreateGeneration]
}

service BodylessService {
    version: "1.0"
    operations: [Complete, Reset]
}

@http(method: "POST", uri: "/complete", code: 204)
operation Complete {
    output: CompleteOutput
}

structure CompleteOutput {}

@http(method: "POST", uri: "/reset", code: 205)
operation Reset {
    output := {
        @required
        @httpHeader("X-Request-ID")
        requestId: String
    }
}

@http(method: "POST", uri: "/matches/{matchId}/events", code: 200)
operation Upload {
    input := {
        @required
        @httpLabel
        matchId: String

        @required
        @httpHeader("X-Request-ID")
        requestId: String

        @required
        @httpHeader("X-Tenant-ID")
        tenantId: String

        @httpHeader("X-Trace-ID")
        traceId: String

        @httpQuery("source-channel")
        source: String

        @required
        events: EventList

        bodyCount: Integer

        bodyEnabled: Boolean

        attributes: Attributes

        @length(max: 1)
        limitedAttributes: Attributes

        attributeGroups: AttributeGroups
    }

    output := {
        @required
        matchId: String

        @required
        requestId: String

        @required
        tenantId: String

        traceId: String

        source: String

        @required
        events: EventList
    }
}

list EventList {
    member: String
}

@length(min: 1, max: 2)
map Attributes {
    key: String
    value: String
}

list AttributeGroups {
    member: Attributes
}

@http(method: "GET", uri: "/items/{itemId}", code: 200)
operation GetItem {
    errors: [MissingSequence, ItemNotFound]
    input := {
        @required
        @httpLabel
        itemId: String
    }

    output := {
        @required
        itemId: String

        @required
        name: String
    }
}

@error("client")
@httpError(409)
structure MissingSequence {
    @required
    message: String
    @required
    expectedSequence: Integer
    @required
    receivedSequence: Integer
    details: ErrorDetails
}

structure ErrorDetails {
    reason: String
}

@error("client")
@httpError(404)
structure ItemNotFound {
    @required
    message: String
}

// Content is served by the redirect target, outside the generated JSON API.
@suppress(["HttpResponseCodeSemantics"])
@readonly
@http(method: "GET", uri: "/content/{contentId}", code: 303)
operation GetContent {
    errors: [ItemNotFound]
    input := {
        @required
        @httpLabel
        contentId: String

        @required
        @httpHeader("X-Content-Access")
        accessToken: String
    }
    output := {
        @required
        @httpHeader("Location")
        location: ContentLocation

        @httpHeader("Cache-Control")
        cacheControl: String
    }
}

@length(min: 1)
string ContentLocation

@range(min: 1, max: 100)
integer PageLimit

@http(method: "GET", uri: "/bindings", code: 200)
operation InspectBindings {
    input := {
        @required
        @httpQuery("limit")
        limit: PageLimit

        @required
        @httpQuery("include-archived")
        includeArchived: Boolean

        @required
        @httpHeader("X-Retry-Count")
        retryCount: Integer

        @httpQuery("offset")
        offset: Integer

        @httpQuery("ratio")
        ratio: Double

        @httpHeader("X-Enabled")
        enabled: Boolean

        @default(7)
        @httpQuery("page-size")
        pageSize: PageLimit

        @default(true)
        @httpHeader("X-Use-Cache")
        useCache: Boolean
    }

    output := {
        @required
        limit: Integer
        @required
        includeArchived: Boolean
        @required
        retryCount: Integer
        offset: Integer
        ratio: Double
        enabled: Boolean
        @required
        pageSize: Integer
        @required
        useCache: Boolean
    }
}

@http(method: "POST", uri: "/generations", code: 202)
operation CreateGeneration {
    input := {
        @required
        id: String
    }
    output := {
        @required
        id: String

        @required
        @httpHeader("Location")
        location: String

        @httpHeader("X-Trace-ID")
        traceId: String
    }
}
