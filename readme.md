# Money Counter Script

A QBCore script for counting and converting marked money bags into stacks to consolidate inventory space.

## Features

- Count total value of marked money bags
- Securely convert bags into stacked bills
- Configurable stack sizes by location
- Progress bars with notifications
- Permission based usage restrictions
- Server side data persistence and validation
- Slash command for admin spawning of bills

## Requirements

- [qb-core](https://github.com/qbcore-framework/qb-core)
- [qb-target](https://github.com/qbcore-framework/qb-target)
- [qb-menu](https://github.com/qbcore-framework/qb-menu)
- [qb-inventory](https://github.com/qbcore-framework/qb-inventory) - For inventory management

## Installation

1. Download the latest version
2. Place `sg-moneycounter` into your `resources` or `standalone` folder (remove `-main` from folder if necessary)
3. Add `ensure sg-moneycounter` to your server.cfg (after all qb scripts), unless in `standalone` folder
4. Configure options in `config.lua` to your liking
5. Restart/start your server

## Usage

- Approach the money counter props at the defined locations
- Select the count money option to tally total value
- Confirm converting bags into stacked bills

## Configuration

The `config.lua` file contains the following customization:
- Locations of money counters
- Counting and converting progress bars
- Permission restrictions
- Stack sizes and conversion rates
- Notifications and effects

## Security

- Count data persisted on server between callbacks
- Input validation on all network events
- Server config prevents client manipulation
- Webhook logging of all transactions

## Credits

- [Nicky](https://forum.cfx.re/u/Sanriku)
- [SG Scripts Discord](https://discord.gg/uEDNgAwhey)