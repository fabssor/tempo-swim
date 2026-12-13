#pragma once

#include <google/protobuf/message.h>

#include <string>
#include <string_view>

namespace tempo {

// Serializes a message using the proto3 JSON mapping (lowerCamelCase names).
std::string toJson(const google::protobuf::Message& message);

// Parses proto3 JSON into `message`. Unknown fields are ignored so older
// servers accept requests from newer clients. Returns false and fills `error`
// on invalid input.
bool fromJson(std::string_view json, google::protobuf::Message& message, std::string* error = nullptr);

}  // namespace tempo
