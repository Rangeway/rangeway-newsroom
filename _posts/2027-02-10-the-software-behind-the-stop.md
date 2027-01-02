---
layout: post
date: 2027-02-10 06:45:00 -0800
title: "The Software Behind the Stop"
subtitle: "We're building the software that will run our locations. Here's what it does, who it's for and what it still has to prove."
author: Zak Winnick
category: blog
description: "Meet Current Mile Labs, the part of our company building Overlook and Wayfinder, and what that software still has to prove."
image: /assets/images/blog2027-02-10-labs.png
---

## The Part Nobody Photographs

When we talk about Current Mile, we usually talk about what you can see: a canopy over the chargers, a comfortable place to sit and a clean restroom. Those are the parts of a stop people remember.

Behind them is a layer nobody takes a picture of. Something has to start the charger, take the payment, send the receipt and notice when a port stops working at 11 o'clock on a Sunday night. When that layer does its job, you never think about it. When it doesn't, the nicest lounge in the state won't save the visit.

I spent more than 15 years in luxury hospitality operations, and hotels depend on the same kind of layer. A guest sees the front desk. Behind it are the systems that know which rooms are ready, what was promised and what needs fixing. A good welcome is hard to give without them.

That's why we have [Current Mile Labs](https://currentmile.link/labs). It's the part of our company that builds software, and it has two products so far. Overlook is for running charging locations. Wayfinder helps find the next one.

## Why Build It Ourselves

A company that wants to run great charging stops has plenty to do without writing software, so it's fair to ask why we're doing it.

The answer is that software shapes so much of the visit. It decides how you pay, what you can see while you wait, how quickly we hear about a fault and what we can do about it before you notice. Those are hospitality decisions, and we want to be the ones making them.

We didn't start from a blank page. Overlook is built on CitrineOS, an open-source project hosted by LF Energy that handles the conversation between chargers and the software that manages them. Chargers have a common language for that conversation, called OCPP, and CitrineOS already speaks it. Starting there lets us spend our time on the parts that guests and operators will use.

## What You'll Notice

Overlook is the system we plan to run our locations on. As a driver, you'll never see most of it. Here's the part you will.

You'll be able to scan a code at the charger and pay by card in your phone's browser, with no app to install. While the car charges, you can check on it from wherever you're sitting. You can stop the session from your phone, and the receipt comes by email. The payment pages work in English and Spanish.

Then there's Live Board. It's a split-flap board for the driver's lounge, in the style of the ones that used to hang in train stations. It shows which chargers are open, how full each car's battery is and about when each one should be ready. You can look up from your coffee and know whether there's time for another.

That last detail matters more than it sounds. Waiting is easier when you know how long it will be. A good host tells you before you have to ask, and a board on the wall can do that for everyone in the room.

Overlook can also publish each location's hours, amenities and open chargers to our website. Once we have locations to show, you'll be able to check before you take the exit.

## What the Operator Sees

The rest of Overlook is for the people running the place.

It puts every charger on one screen and sends an alert when one faults or drops offline. From a desk, someone can see what's plugged in, read a charger's log, reset it or stop a session. Over time, it shows which locations are busy, which hours are quiet and which hardware is causing trouble.

It also takes care of some paperwork. Many charging locations share a property with a business that's owed something every month. Overlook works out the amount and emails the statement, so the operator doesn't have to rebuild a spreadsheet every time the calendar turns.

## Choosing the Right Corner

Wayfinder starts much earlier, before there's a site at all.

Type in a city and it suggests up to five places to look first. It estimates where EV drivers who can't charge at home live and work. It also estimates how many long road trips pass nearby and how much charging those cars will need. Then it accounts for the fast chargers that are already there. You can check a single address the same way, anywhere in the 50 states and Washington, D.C.

We use it to decide where to look, and we're careful not to ask it for more than that. Wayfinder isn't a revenue forecast, and it hasn't been tested against real charger usage. It shows fleet and private chargers, but it doesn't estimate how much charging fleets need.

There's plenty it can't see. It doesn't know whether a corner feels comfortable after dark, whether there's a good cup of coffee next door or whether the owner would like to have us. Wayfinder can tell us which corner deserves a visit. Somebody still has to go and stand on it.

## What It Still Has to Prove

We haven't opened a location yet, which means Overlook has never worked a holiday weekend. We've been testing it with simulated chargers, and simulated chargers are more patient than people.

Those tests have been useful. Overlook has started sessions, measured the energy, worked out the price and stopped them again, on three versions of that common charger language. It's a good beginning, and it's still a simulation.

Real chargers, real weather and real drivers will teach us things a test can't. We expect to change parts of Overlook once they do. I'd rather tell you that now than pretend it arrived finished.

## When It Works

Picture a stop a few hours into a long drive. You plug in, scan the code, pay and head for the driver's lounge.

Your charger is already up on the board. It shows how full your battery is and about when you'll be ready to go, so you know whether this is a quick stretch of the legs or a proper sit-down with a coffee.

Every so often the flaps turn and half the room looks up, the way people do at a train station. When your line changes to Almost Ready, you finish your coffee, round up whoever wandered off and walk back to the car.

You won't think about the software that did any of that. You'll just notice that, for once, nobody in the car had to ask how much longer.
