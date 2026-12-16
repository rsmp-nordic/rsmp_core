.. _signal-exchange-list:

Signal Exchange List (SXL)
==========================
A signal exchange list (:term:`SXL`) specifies the interface for a type of equipment or area of functionality.

An SXL is identified by its name, and is published with a version following Semantic Versioning (SemVer) rules.

An SXL is defined using YAML format.

An SXL defines component types, and the alarm, command, and status messages used to interact with these component types.

An SXL can depend on other SXLs, and can then rely on component types and message codes from these SXLs.

A site implements one or more SXLs.

.. _sxl-overview:

Overview
--------

.. _sxl-name:

Name and Description
^^^^^^^^^^^^^^^^^^^^
An SXL is identified by a ``name``, e.g. ``nordic/tlc`` or ``nordic/tlc/advanced``.

Forward slashes can be used to organize names in a hierarchy.
Names follow :ref:`identifier-paths`, using only lowercase ASCII letters,
digits, hyphens and underscores within each segment. Leading or trailing
slashes and empty segments are not allowed.

A site cannot use two SXLs with the same name. SXL names should therefore be globally unique.

To enhance visibility and interoperability, RSMP Nordic maintains a global registry of unique SXL names.
To register an SXL, the name must be unique. If it relates to a specific country or region it
must include a top-level part in the form ``<country_code>/...`` or ``<region>/...``,
e.g. ``se/...`` or ``eu/...``.

Unregistered SXLs can be used, but are not guaranteed to be unique and could therefore cause name clashes
if used together with other SXLs. We therefore recommend registering all SXLs that are intended for public use.

Some legacy SXL use names without slashes, e.g. ``tlc`` for the Nordic Traffic Light Controller SXL.

The ``description`` gives a short, human-readable description of the SXL.

.. code-block:: yaml

  meta:
    name: nordic/tlc
    description: Nordic Traffic Light Controllers

.. _sxl-version:

Version
^^^^^^^
``meta.version`` identifies the SXL release, e.g. ``1.3.1``, and must follow Semantic Versioning conventions.

Given a version number MAJOR.MINOR.PATCH, you must increment the:

- MAJOR version when you make incompatible changes
- MINOR version when you add functionality in a backward compatible manner
- PATCH version when you make backward compatible bug fixes

Preview and build info cannot be used as part of version strings.

``meta.schema_version`` identifies the RSMP Core version that defines the YAML
format used by the SXL document. ``meta.minimum_core_version`` specifies the
earliest RSMP Core version that supports the messages and behaviour the SXL
requires.

.. code-block:: yaml

  meta:
    version: 1.3.1
    schema_version: 3.3.0
    minimum_core_version: 3.2.2

In this example, SXL release ``1.3.1`` uses the YAML format defined by Core
``3.3.0`` and can be used on a connection running Core ``3.2.2``.

SXL versions are used to resolve dependencies and determine which SXLs can
be used on the connection. See :ref:`version-negotiation`.

.. _sxl-scope:

Scope
^^^^^
The top-level ``scope`` sets the scope for component types and message codes throughout an SXL document.
If ``scope`` is omitted, the scope is the SXL's :ref:`name <sxl-name>`. A named scope such as
``nordic/tlc`` follows :ref:`identifier-paths` and has no leading or trailing slash.
Set ``scope: /`` to select the root scope.

Within the SXL, a component type or message code without a leading slash resolves relative to
the document scope. For example, in scope ``nordic/tlc``, the command ``plan/set`` resolves to
``nordic/tlc/plan/set``. A leading slash resolves a name from the root and is removed from the
fully qualified identifier. For example, ``/other/dl`` refers to the component type ``other/dl``
supplied by a dependency. A message defined for that component type still resolves from the
document scope unless its code starts with a slash.

In the root scope, definitions can use their fully qualified names directly.

.. code-block:: yaml

  scope: /
  components:
    nordic/tlc/tc:
      description: Traffic light controller
  alarms:
    nordic/tlc/deadlock:
      description: Signal plan causes deadlock
      targets: {component: [nordic/tlc/tc]}
  statuses:
    nordic/tlc/plan/current:
      description: Get the current signal plan
      targets: {component: [nordic/tlc/tc]}
  commands:
    nordic/tlc/plan/set:
      description: Set signal plan
      targets: {component: [nordic/tlc/tc]}

An SXL named ``nordic/tlc`` can use its default scope for the same definitions.

.. code-block:: yaml

  meta:
    name: nordic/tlc
  components:
    tc:
      description: Traffic light controller
  alarms:
    deadlock:
      description: Signal plan causes deadlock
      targets: {component: [tc]}
  statuses:
    plan/current:
      description: Get the current signal plan
      targets: {component: [tc]}
  commands:
    plan/set:
      description: Set signal plan
      targets: {component: [tc]}

RSMP messages must use fully qualified component types and message codes without a leading slash.
For either example, a command request uses ``nordic/tlc/plan/set`` and a deadlock alarm uses ``nordic/tlc/deadlock``.

The base SXL ``nordic/tlc`` uses its name as its default scope. The extension ``nordic/tlc/advanced``
can set ``scope: nordic/tlc`` to define additional messages in the same scope.
SXLs used together must define distinct fully qualified component types and message codes.
Sharing a scope allows an SXL to be split into modules, extended, or replaced while preserving existing identifiers.

.. _sxl-component-types:

Component Types
^^^^^^^^^^^^^^^
An SXL defines the available :term:`component` types. Components are the logical or physical part of a site.

.. code-block:: yaml

  meta:
    name: nordic/tlc
  components:
    sg:
      description: Signal group
    dl:
      description: Detector logic

Each type must have a short description.

.. _sxl-messages:

Messages
--------

The content of **Alarm**, **Status** and **Command** messages is defined in the SXL.
The :ref:`aggregated-status-message` and its :ref:`state-bits` are defined solely
by the core specification.

.. _message-code-ids:

Fully qualified message code IDs follow :ref:`identifier-paths`. For example, the command
``plan/set`` in :ref:`scope <sxl-scope>` ``nordic/tlc`` has the code ID ``nordic/tlc/plan/set``.
The message type determines whether a code identifies an alarm, status or command.

An SXL defines its message codes under the top-level ``alarms``, ``statuses`` and ``commands`` keys.

.. _sxl-targets:

Targets
^^^^^^^
Each alarm, status or command definition must include a ``targets`` mapping. For an alarm,
the mapping must contain only ``component``, listing one or more allowed component types.
For example, ``targets: {component: [sg, dl]}`` allows the alarm to address one signal group
or one detector logic per message.

A status or command must declare at least one of the following target forms. Omitting an
entry means that the code does not accept that target form.

.. code-block:: yaml

  targets:
    component: [sg, dl]
    subtree: [sg, dl]
    site: true

* ``component`` lists the types accepted for a single component.
* ``subtree`` lists the component types selected within a subtree. The resulting collection can include
  a mix of the listed types. The SXL defines what the message means for that collection.
* ``site: true`` accepts the site itself as a target.

Component types in ``targets`` follow the same :ref:`scope rules <sxl-scope>` as their definitions.
For example, in scope ``nordic/tlc``, ``sg`` resolves to ``nordic/tlc/sg`` and ``/other/dl`` resolves to ``other/dl``.
See :ref:`addressing-components` for the corresponding ``cId`` selectors and
:ref:`component_ordering` for the order of selected components.

SXL YAML format
^^^^^^^^^^^^^^^

For each message code, ``attributes`` maps each attribute name to the schema
for its value. Attributes define command arguments and the return values of
statuses and alarms. Each command and status must define at least one
attribute. An alarm can omit ``attributes``.

The following example omits ``scope``, so the SXL name ``nordic/tlc`` sets the
default scope. The alarm ``lamp/serious`` resolves to ``nordic/tlc/lamp/serious``.
The ``colors`` attribute is an array whose elements use the named type ``alarmColor``.

.. code-block:: yaml

  meta:
    name: nordic/tlc
    version: 1.3.0
    schema_version: 3.3.0
    minimum_core_version: 3.3.0
  types:
    alarmColor:
      type: string
      enum: [red, yellow, green]
  components:
    signal_group:
      description: Signal group
  alarms:
    lamp/serious:
      description: Serious lamp error
      targets: {component: [signal_group]}
      priority: 2
      category: D
      attributes:
        colors:
          type: array
          items:
            type: alarmColor
          uniqueItems: true

The alarm report must include ``colors`` in ``rvs``, for example
``"rvs": [{"n": "colors", "v": ["red", "yellow"]}]``. The ``colors`` array may be empty.

Declared attributes are required by default in command requests and in alarm
reports that carry ``rvs``. List optional attribute names in ``optional`` alongside
``attributes``. For example, ``optional: [timeout]`` allows the sender to omit the
``timeout`` argument. Status attributes can be requested and subscribed to individually.

Each attribute value has its own schema written in YAML using JSON Schema
Draft 2020-12 with the type extensions described below. For example,
``items`` describes each array element, ``prefixItems`` describes tuple positions,
and an object-valued attribute uses ``properties`` and ``required`` to define
the fields within that object. Use ``enum`` for allowed values,
``minimum`` and ``maximum`` for inclusive bounds, and
``additionalProperties: false`` to close an object. Quote the type name ``"null"``
in YAML. An empty schema ``{}`` accepts any JSON value.

A type name can refer to a JSON type, a :ref:`Core data type <data_types>`, or a
schema in the document's top-level ``types`` mapping. Named schemas can refer to
one another. Names are case-sensitive and must be distinct from built-in types.
For Core numeric-string types, ``minimum`` and ``maximum`` describe the numeric
value encoded in the string. For a comma-separated numeric list the bounds
apply to every element.

The alarm contains the fields:

- ``description`` is the alarm description
- ``category`` is the alarm category
- ``priority`` is the alarm priority
- ``externalAlarmCodeId`` is the :term:`External alarm code id`

The status contains the fields:

- ``description`` is the status description

The command contains the fields:

- ``description`` is the command description
- ``command`` is optionally used for RPC (Remote Procedure Call)

.. _alarm-description:

Alarm description
^^^^^^^^^^^^^^^^^
The format of the description is free of choice but has the following
requirements:

- Description is unique for the component type
- Description is defined in cooperation with the Purchaser before use

.. _alarm-category:

Alarm category
^^^^^^^^^^^^^^
The alarm category is defined by a single character, either ``T`` or ``D``.

==========  ===============
Value       Description
==========  ===============
T           Traffic alarm
D           Technical alarm
==========  ===============

A **traffic alarm** indicates events in the traffic related functions or the
technical processes that affect traffic.

A couple of examples from a tunnel:

- Stopped vehicle
- Fire alarm
- Error which affects message to motorists
- High level of :math:`CO_{2}` in traffic room
- etc.

**Technical alarms** are alarms that do not directly affect the traffic.
One example of technical alarm is when an impulse fan stops working.

.. _alarm-priority:

Alarm priority
^^^^^^^^^^^^^^
The priority of the alarm.

Defined in the SXL as a single character, ``1``, ``2`` or ``3``.

The following values are defined:

=====  ==============================
Value  Description
=====  ==============================
1      Alarm that requires immediate action.
2      Alarm that does not require immediate action, but action is planned during the next work shift.
3      Alarm that will be corrected during the next planned maintenance shift.
=====  ==============================

Functional differences between message types
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
The following table defines the functional differences between message types.

.. tabularcolumns:: |\Yl{0.20}|\Yl{0.40}|

.. table:: Functional differences

   =================  =========================================
   Message type       Sent when
   =================  =========================================
   Alarm              On change *or* request
   Aggregated status  On establishment, change *or* request
   Status             On request *or* according to subscription
   Command            On request
   =================  =========================================

Arguments and return values
^^^^^^^^^^^^^^^^^^^^^^^^^^^
An SXL can define any number of attributes for a message code. Each entry
in the corresponding RSMP array carries the attribute name in ``n``.
Binary values, such as bitmap images, use the ``base64`` type.

.. table:: Named values in RSMP messages

   ============================  ============  =======  =======
   Message type                  Role          Array    Value
   ============================  ============  =======  =======
   Alarm report                  Return value  ``rvs``  ``v``
   StatusResponse, StatusUpdate  Return value  ``sS``   ``s``
   CommandRequest                Argument      ``arg``  ``v``
   CommandResponse               Return value  ``rvs``  ``v``
   ============================  ============  =======  =======

Aggregated status messages carry Core-defined state bits.

.. _sxl-composition:

Composition
-----------

.. _sxl-dependencies:

Dependencies
^^^^^^^^^^^^
An SXL can declare dependency on other SXLs. It can then rely on the definitions of component types,
message codes or behaviour from those SXLs.

For example, a basic SXL ``nordic/tlc`` might define the component type ``nordic/tlc/dl`` for detector logics,
and some messages to interact with this component type.

Another SXL ``nordic/tlc/advanced`` might depend on ``nordic/tlc``.
It can then define a command like ``nordic/tlc/adaptive`` which operates on the component type ``nordic/tlc/dl`` already
defined in ``nordic/tlc``

Dependencies are listed using SXL names and a version requirement string.
The order of dependencies is not significant.

.. code-block:: yaml

  meta:
    name: nordic/tlc/advanced
  scope: nordic/tlc
  dependencies:
    nordic/tlc: "~4.3"

Version requirement strings support exact version, comparison operators ``>``, ``>=``, ``<``, ``<=`` and the compatibility operator ``~``.

.. list-table:: Version requirement operators
   :header-rows: 1

   * - Requirement
     - Translation
   * - "1.3.1"
     - exact version 1.3.1 only
   * - ">=1.3.0"
     - version 1.3.0 or higher
   * - "<2.0.0"
     - any version lower than 2.0.0
   * - "~1.3"
     - any version from 1.3 compatible with it according to semantic versioning rules, i.e. >=1.3.0 and <2.0.0.

Two comparison operators can be combined with ``and``:

.. list-table:: Version requirement combination
   :header-rows: 1

   * - Requirement
     - Translation
   * - ">=1.3.0 and <2.0.0"
     - any version from 1.3.0 (inclusive) to 2.0.0 (exclusive)

To ensure that dependency resolution works as intended, you must update
the SXL version correctly when making changes to an SXL, according to Semantic
Versioning (SemVer) rules, please see the section on :ref:`sxl-version`.

Before an SXL is published or updated, dependencies must be resolved to
ensure that dependencies can be met and no component types or message codes clash.

If resolution succeeds, a manifest is produced which lists the exact version of all SXLs in the dependency tree,
including the SXL itself. The manifest must be published together with the SXL.


.. _sxl-list:

SXL List
^^^^^^^^
A site can support one or more SXL. The supported SXLs are listed as part of the Version message sent by
the site as part of the connection handshake.

For each SXL, the site must send its name, exact version and :ref:`scope <sxl-scope>`. Order is not significant.

If an SXL is listed, the site must implement the full SXL, including all components, messages and behavior defined
in the SXL.

Dependency SXLs will not be exposed unless explicitly listed by the site.
For example, if a site lists ``nordic/tlc/advanced`` but not ``nordic/tlc``,
the supervisor will not be able to use any of the messages defined in ``nordic/tlc``,
even if ``nordic/tlc/advanced`` depends on ``nordic/tlc``.
