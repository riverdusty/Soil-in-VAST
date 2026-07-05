# Soil for the VAST Platform

A port of [Soil](https://github.com/ApptiveGrid/Soil) — the transactional
object database for Pharo by ApptiveGrid — to the **VAST Platform**
(VA Smalltalk) by Instantiations.

Soil stores object graphs directly (no ORM, no SQL), with a simple,
inspectable on-disk format. This port brings the core object store to VAST.

## Status

**The core object store is working and tested on VAST 2026.** You can create a
database, store an object graph in a transaction, commit it, reopen the
database, and read the graph back — including large graphs with cycles, shared
references, and lazily-loaded sub-clusters.

### What works

- **Serialization** of the common Smalltalk types: `nil`, `true`/`false`,
  `SmallInteger`/`LargePositiveInteger`/`LargeNegativeInteger`, `Float`
  (bit-exact), `Character`, `String`, `Symbol`, `ByteArray`, `Array`,
  `OrderedCollection`, `Dictionary`, `IdentityDictionary`, `Association`,
  `Class`, and generic fixed-instance-variable objects — with **object
  identity** preserved across cycles and shared references.
- **Persistent storage**: append-only object files + index files, organised
  into segments, with 8-byte object ids (`segment:index`).
- **Transactions**: `createOnPath:` / `openOnPath:` / `newTransaction` /
  `root:` / `root` / `commit`.
- **Multi-cluster graphs with lazy loading**: objects made *roots* are stored
  as separate clusters and returned as lazy proxies that resolve on demand.
- **`SoilPersistentDictionary`**: a dictionary whose keys are stored inline and
  whose values are separate, lazily-loaded roots — the typical Soil database
  root.

### Not yet ported (deferred)

- **Disk B-tree / skip-list indexes** (`SoilIndexedDictionary`) — sorted /
  range-query indexes. Large, page-based, and entangled with the journal.
  (The behaviour registry currently uses a linear meta-segment scan instead of
  the skip-list.)
- **Write-ahead journal**, checkpoints, and crash recovery.
- **Concurrency / file locking** — the port targets single-image use for now
  (the CFS region-lock hooks are stubbed).
- Schema migration (instance-variable/class-rename versioning),
  CompiledMethod/block (bytecode) serialization, Roassal visualisation,
  garbage collection, and Rhizome distribution.

## Installation

VAST's `new` does **not** send `#initialize`, and this port avoids overwriting
any kernel-class methods (it only adds new, `soil`-prefixed selectors). File the
sources into a single VAST application (named `Soil` in the reference image),
**in order**:

```
src/00-Soil-Foundation.st      "CFS streams, UTF-8, length-encoded integers"
src/01-Soil-Serializer.st      "serializer / materializer"
src/02-Soil-Storage.st         "object ids, object/index files"
src/03-Soil-FileReference.st   "CFS directory facade"
src/04-Soil-Store.st           "segments, repository, records, transaction, SoilDatabase"
src/05-Soil-Multicluster.st    "proxies, multi-cluster, SoilPersistentDictionary"
```

Each file ends its suite with a self-test; evaluate e.g. `SoilStoreTest run`
(answers a report ending in `ALL PASS`).

> **Note on the name.** The `Soil` global is the ENVY *application*, so the
> database class is named **`SoilDatabase`**. Class-side redirects on the `Soil`
> application let the documented `Soil createOnPath:` / `Soil openOnPath:`
> entry points forward to `SoilDatabase`.

## Usage

```smalltalk
"Create a database and store an object graph"
db := SoilDatabase createOnPath: 'mydb'.
txn := db newTransaction.
txn root: myModelRoot.
txn commit.
db close.

"Reopen and read it back"
db := SoilDatabase openOnPath: 'mydb'.
myModelRoot := db newTransaction root.
```

### Persistent dictionary (lazy-loading root)

```smalltalk
db := SoilDatabase createOnPath: 'company'.
txn := db newTransaction.
people := SoilPersistentDictionary new.
people at: #alice put: (Person name: 'Alice').   "each value becomes its own cluster"
people at: #bob   put: (Person name: 'Bob').
txn root: people.
txn commit.
db close.

db := SoilDatabase openOnPath: 'company'.
people := db newTransaction root.        "keys are loaded; values are not"
(people at: #alice) name.                "-> 'Alice'  (this value loads on demand)"
```

## Differences from Pharo Soil

- **Chunk file-in format** (VAST interchange), not Tonel/Metacello.
- **On-disk format is not binary-compatible** with Pharo Soil — the port is free
  to use VAST-friendly encodings (e.g. `Float` is stored as sign + integer
  mantissa + power-of-two exponent, since VAST `Float` has no `timesTwoPower:`).
- **Proxies resolve on access.** VAST has no `ProtoObject`, so a fully
  transparent proxy isn't possible; `SoilPersistentDictionary>>at:` returns the
  resolved object rather than a proxy.
- **No kernel-class edits.** All extensions to core classes use new,
  `soil`-prefixed selectors so filing in never requires a scratch edition of a
  base application.

## Credits & licence

This is a port of [Soil](https://github.com/ApptiveGrid/Soil) by ApptiveGrid.
Original design and code © the Soil authors; see the upstream repository for the
licence. This VAST port maintains the same licence.
