#include "storage/store.h"

#include "common/proto_json.h"
#include "storage/migrations.h"

namespace tempo::storage {

Store::Store(const std::string& databasePath) : db_(databasePath)
{
    migrate(db_);
}

void Store::setCommitListener(CommitListener listener)
{
    std::lock_guard lock(mutex_);
    listener_ = std::move(listener);
}

std::int64_t Store::revision()
{
    std::lock_guard lock(mutex_);
    auto stmt = db_.prepare("SELECT CAST(value AS INTEGER) FROM meta WHERE key = 'revision'");
    return stmt.step() ? stmt.columnInt64(0) : 0;
}

void Store::writeAudit(std::int64_t revision, const ChangeContext& context, std::string_view entity,
                       std::int64_t entityId, std::string_view action, const google::protobuf::Message* oldValue,
                       const google::protobuf::Message* newValue)
{
    auto stmt = db_.prepare(
        "INSERT INTO audit_log (revision, client, entity, entity_id, action, old_value, new_value) "
        "VALUES (?, ?, ?, ?, ?, ?, ?)");
    stmt.bind(1, revision).bind(2, context.client).bind(3, entity).bind(4, entityId).bind(5, action);
    if (oldValue) {
        stmt.bind(6, toJson(*oldValue));
    } else {
        stmt.bindNull(6);
    }
    if (newValue) {
        stmt.bind(7, toJson(*newValue));
    } else {
        stmt.bindNull(7);
    }
    stmt.run();
}

}  // namespace tempo::storage
