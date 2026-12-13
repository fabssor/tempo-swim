#pragma once

#include <stdexcept>

namespace tempo {

// Invalid input from a client (mapped to HTTP 400).
class ValidationError : public std::invalid_argument {
public:
    using std::invalid_argument::invalid_argument;
};

// A referenced entity does not exist (mapped to HTTP 404).
class NotFoundError : public std::runtime_error {
public:
    using std::runtime_error::runtime_error;
};

}  // namespace tempo
