# TimeTrace ContentProvider Contract (for Flutter)

**Authority:** `com.example.timetrace2.provider`  
**Required Permission (`AndroidManifest.xml`):**
```xml
<uses-permission android:name="com.example.timetrace2.permission.READ_TIMETRACE" />
```
> **Note:** Read-only provider (`insert`, `update`, `delete` throw `UnsupportedOperationException`).

## URIs & MIME Types

| Resource | URI | MIME Type |
| --- | --- | --- |
| Activities (all) | `content://com.example.timetrace2.provider/activities` | `vnd.android.cursor.dir/vnd.com.example.timetrace2.activity` |
| Activity by ID | `content://com.example.timetrace2.provider/activities/<id>` | `vnd.android.cursor.item/vnd.com.example.timetrace2.activity` |
| Categories (all) | `content://com.example.timetrace2.provider/categories` | `vnd.android.cursor.dir/vnd.com.example.timetrace2.category` |
| Category by ID | `content://com.example.timetrace2.provider/categories/<id>` | `vnd.android.cursor.item/vnd.com.example.timetrace2.category` |

## Columns

### `activities` (`time_entry`)
- `_id` (`INTEGER`)
- `user_id` (`INTEGER`)
- `category_id` (`INTEGER`)
- `title` (`TEXT`)
- `start_time` (`INTEGER`, epoch millis)
- `end_time` (`INTEGER`, epoch millis)
- `duration_seconds` (`INTEGER`)
- `source` (`TEXT`)
- `created_at` (`INTEGER`, epoch millis)
- `updated_at` (`INTEGER`, epoch millis)

### `categories` (`category`)
- `_id` (`INTEGER`)
- `user_id` (`INTEGER`)
- `name` (`TEXT`)
- `color` (`TEXT`, hex string e.g. `#RRGGBB`)
- `description` (`TEXT`, nullable)
- `is_default` (`INTEGER`, 0/1)
- `created_at` (`INTEGER`, epoch millis)

## Change Notifications
`ContentResolver.notifyChange` is called on:
- `content://com.example.timetrace2.provider/activities` after timer/timeline inserts, updates, deletes, and category deletes (cascade).
- `content://com.example.timetrace2.provider/categories` after category inserts, updates, and deletes.
