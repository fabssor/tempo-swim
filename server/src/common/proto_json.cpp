#include "common/proto_json.h"

#include <google/protobuf/util/json_util.h>

namespace tempo {

std::string toJson(const google::protobuf::Message& message)
{
    google::protobuf::util::JsonPrintOptions options;
    options.always_print_primitive_fields = true;
    std::string out;
    // Serializing a valid in-memory message cannot fail.
    (void)google::protobuf::util::MessageToJsonString(message, &out, options);
    return out;
}

bool fromJson(std::string_view json, google::protobuf::Message& message, std::string* error)
{
    google::protobuf::util::JsonParseOptions options;
    options.ignore_unknown_fields = true;
    auto status = google::protobuf::util::JsonStringToMessage(
        google::protobuf::StringPiece(json.data(), json.size()), &message, options);
    if (!status.ok()) {
        if (error) {
            *error = std::string(status.message());
        }
        return false;
    }
    return true;
}

}  // namespace tempo
