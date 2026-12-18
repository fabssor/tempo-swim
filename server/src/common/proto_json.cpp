#include "common/proto_json.h"

#include <google/protobuf/util/json_util.h>

namespace tempo {

std::string toJson(const google::protobuf::Message& message)
{
    google::protobuf::util::JsonPrintOptions options;
    // Print fields with default values too. Newer protobuf (vcpkg, Windows) renamed the option;
    // the generic lambda lets us pick whichever the installed version has.
    [](auto& o) {
        if constexpr (requires { o.always_print_fields_with_no_presence = true; }) {
            o.always_print_fields_with_no_presence = true;
        } else {
            o.always_print_primitive_fields = true;
        }
    }(options);
    std::string out;
    // Serializing a valid in-memory message cannot fail.
    (void)google::protobuf::util::MessageToJsonString(message, &out, options);
    return out;
}

bool fromJson(std::string_view json, google::protobuf::Message& message, std::string* error)
{
    google::protobuf::util::JsonParseOptions options;
    options.ignore_unknown_fields = true;
    // A std::string converts to the parameter type of every protobuf version (StringPiece in
    // 3.x, absl::string_view in newer ones, where StringPiece no longer exists).
    // Parsing replaces what the message held. Older protobuf cleared it itself, newer versions
    // merge into it, so do it here.
    message.Clear();
    const std::string text(json);
    auto status = google::protobuf::util::JsonStringToMessage(text, &message, options);
    if (!status.ok()) {
        if (error) {
            *error = std::string(status.message());
        }
        return false;
    }
    return true;
}

}  // namespace tempo
