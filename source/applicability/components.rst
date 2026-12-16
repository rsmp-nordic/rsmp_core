.. _components:

Components
==========
Components represent physical or logical parts of a site.
For example, a traffic light controller might have signal group and detector logic components.

A component has:

* a type
* an id
* a name
* internal data and state

.. _identifier-paths:

Identifier Paths
----------------
Component IDs, component types, SXL names and message code IDs use nonempty
paths consisting of one or more segments separated by a single forward slash
``/``. They must not start or end with a slash, and segments must not be empty.
For example, ``tlc/sg`` is valid, while ``/tlc/sg``, ``tlc/sg/`` and ``tlc//sg``
are not.

Segments contain only ASCII letters (``A-Z``, ``a-z``), digits (``0-9``),
hyphens and underscores. SXL names use only lowercase letters. Component IDs
also allow plus signs and equal signs.

A named :ref:`SXL scope <sxl-scope>` follows the same path rules. The root scope is ``/``.
:ref:`Component selectors <addressing-components>` have separate syntax for selecting subtrees, all matching components or the site itself.

.. _component-type:

Component Type
--------------
Component types are defined by SXLs.

For example, an SXL for traffic light controllers might define the component types ``nordic/tlc/sg`` for
signal groups and ``nordic/tlc/dl`` for detector logics.

Component types are used in SXLs when defining which alarms, commands and statuses apply to which components.

Component types must be unique within the SXL where they are defined, but does not have to be globally unique.
The SXLs that define the same component type therefore canont be used together on the same site.

Component type IDs follow :ref:`identifier-paths`, using ASCII letters,
digits, hyphens and underscores within each segment.

.. _component-id:

Component ID
------------
Component IDs are used to identify components.
They follow :ref:`identifier-paths`, using ASCII letters, digits, hyphens,
plus signs, equal signs and underscores within each segment.

Forward slashes ``/`` can be used to organise components into a hierarchy.

The :term:`site id` should not be included as part of the ID, but is allowed to easy migration from the previous format.

Examples::

  dl/bus/b2
  dl/north/a
  dl/radar/1
  dl/radar/2
  intersection/1/sg/6
  sensors/bus/A8
  sg/1
  tc

A component ID must not start or end with a slash.
Empty levels, e.g. ``sg//1``, are not allowed.

Even though it's often natural to organize components by type, for example by placing signal groups
of a traffic light controller under the path ``groups/``, there is no requirement to include the
component type in a component ID, or include it at a specific location in the ID.

You cannot safely infer the component type from the component ID alone.
Instead you should rely on the ``ComponentList`` message, which will explicitly list the component
types of all components, e.g. ``nordic/tlc/sg`` for signal group component.

.. _addressing-components:

Addressing Components
^^^^^^^^^^^^^^^^^^^^^
In SXL-defined messages, ``cId`` selects a target for the command, status or alarm.
Alarms accept only the single-component form. The SXL declares the accepted component types
for each code and the target forms for commands and statuses in :ref:`sxl-targets`.

.. list-table:: Component selectors
   :header-rows: 1

   * - Form
     - Example ``cId`` (JSON)
     - Meaning
   * - Component
     - ``"north/groups/1"``
     - The component with that exact ID. Its type must be one of the accepted component types.
   * - Subtree
     - ``"north/"``
     - All matching descendants at any depth. The ID must begin with ``north/``, which excludes ``north`` itself.
   * - Subtree (root)
     - ``"/"``
     - All matching components in the site's component list.
   * - Site
     - ``null``
     - The site as a single entity.

To resolve a subtree selector, take the entries under the selected path from the current :ref:`component-list`
and keep those whose ``type`` matches one of the resolved component types in ``targets.subtree``.
Use the order received in the list (see :ref:`component_ordering`). A collection may contain zero, one or
several components. The site assigns the component IDs independently of the SXL scope and component types.

Each entry in ComponentList must use an exact component ID.

.. _component-name:

Component Name
--------------
A component can have a human-readable name, e.g. "Radar detector, northbound".
A name is recommended, but not required.

Component names use UTF-8 and can contain any printable character.
Space is the only allowed whitespace character.

.. _component-data:

Component Data and State
------------------------
A component typically has internal data and state relevant to its function.

Such data can be read and modified using Alarms, Commands and Statuses defined
in a relevant SXL.

For example, a traffic light signal group might have an internal state
signifying whether it's currently green, yellow or red. An SXL for traffic light controllers
might define a status to read the current colour of a signal group component, and maybe
commands to request that a group turns green or red.

.. _component_ordering:

Component Ordering
------------------
As part of the connection sequence, the site sends a :ref:`component-list` message which lists
all components on the site.

The site must order the components in the component list using :ref:`natural-sorting` of their component IDs.
This ensures that the list is predictable and human-readable.

However, the supervisor must always use the order of the components as received in the :ref:`component-list` message,
even if the site has failed to sort them correctly.

The component list items are indexed starting from zero and have no gaps.
When working with compact data structures, placeholders for missing components will therefore never be used.

As an example, a site might have these component IDs:

  0: dl/north
  1: dl/south
  2: sg/1
  3: sg/2
  4: tc


The ordering can be relied on to reference many components in a compact way, by using short integer indexes,
indicating the position in the ordered list.

For example, you can send a string where each character relates to a specific component.

You can also index subsets of components, by enumerating items in the subset starting from zero,
while using the ordering of the full list. For example the subset of signal groups at ``sg/`` would have the
following indexes:

  0: sg/1
  1: sg/2

If we assume a status update with the string "RG" is sent to indicate the
state of signal groups under the path ``sg/`` then:

* The character at index 0 in the string is ``R``, thus ``sg/1`` is in state ``R``.
* The character at index 1 in the string is ``G``, thus ``sg/2`` is in state ``G``.

The ordering defined by the :ref:`component-list` is stable. It does not change
unless a new :ref:`component-list` message is received (e.g. after a reconnection).
This means the mapping between list positions and component IDs remains constant,
while the values in status messages will change over time.

You cannot safely rely on integer parts of component IDs for indexing, because they:

* might not be unique across component types
* might not be sequential
* might not start from zero
* might not be present

Instead you must rely on the ordering provided by the :ref:`component-list` message.
