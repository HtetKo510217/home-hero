//
//  BrowseView.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI

struct CategoryItem: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let iconName: String
    let color: Color
    let items: [String]
}

struct BrowseView: View {
    @State private var searchText = ""
    
    let categories: [CategoryItem] = [
        CategoryItem(
            title: "Home Maintenance",
            description: "Essential tasks and tips for keeping your home in top condition",
            iconName: "house.fill",
            color: .blue,
            items: ["HVAC Maintenance", "Plumbing Basics", "Electrical Safety", "Seasonal Checklist", "Lawn Care"]
        ),
        CategoryItem(
            title: "DIY Projects",
            description: "Step-by-step guides for home improvement projects",
            iconName: "hammer.fill",
            color: .orange,
            items: ["Painting Tips", "Basic Carpentry", "Furniture Restoration", "Wall Repair", "Tile Installation"]
        ),
        CategoryItem(
            title: "Organization",
            description: "Methods and systems to keep your home organized",
            iconName: "folder.fill",
            color: .green,
            items: ["Closet Systems", "Garage Organization", "Kitchen Storage", "Digital Organization", "Decluttering Tips"]
        ),
        CategoryItem(
            title: "Smart Home",
            description: "Guides for setting up and optimizing smart home devices",
            iconName: "lightbulb.fill",
            color: .purple,
            items: ["Smart Lighting", "Security Systems", "Voice Assistants", "Smart Thermostats", "Home Automation"]
        ),
        CategoryItem(
            title: "Cleaning Guides",
            description: "Effective cleaning methods for every part of your home",
            iconName: "spray.fill",
            color: .teal,
            items: ["Deep Cleaning", "Quick Cleaning Routines", "Natural Cleaning Solutions", "Stain Removal", "Appliance Cleaning"]
        )
    ]
    
    var filteredCategories: [CategoryItem] {
        if searchText.isEmpty {
            return categories
        } else {
            return categories.filter { category in
                category.title.lowercased().contains(searchText.lowercased()) ||
                category.description.lowercased().contains(searchText.lowercased()) ||
                category.items.contains { $0.lowercased().contains(searchText.lowercased()) }
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    // Search Bar
                    searchBar
                    
                    // Categories
                    LazyVStack(spacing: 16) {
                        ForEach(filteredCategories) { category in
                            NavigationLink(destination: CategoryDetailView(category: category)) {
                                categoryCard(category: category)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 16)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Browse")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search guides and projects...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.top, 10)
        .padding(.bottom, 5)
    }
    
    // MARK: - Category Card
    private func categoryCard(category: CategoryItem) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    Circle()
                        .fill(category.color)
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: category.iconName)
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(category.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(category.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(category.items.prefix(3), id: \.self) { item in
                    HStack {
                        Image(systemName: "doc.text")
                            .font(.system(size: 14))
                            .foregroundColor(category.color)
                        
                        Text(item)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                }
                
                if category.items.count > 3 {
                    Text("+ \(category.items.count - 3) more")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 4)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
}

// MARK: - Category Detail View
struct CategoryDetailView: View {
    let category: CategoryItem
    
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        ZStack {
                            Circle()
                                .fill(category.color)
                                .frame(width: 60, height: 60)
                            
                            Image(systemName: category.iconName)
                                .font(.system(size: 30))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(category.title)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(category.description)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            
            Section(header: Text("Guides & Resources")) {
                ForEach(category.items, id: \.self) { item in
                    NavigationLink(destination: GuideDetailView(title: item, category: category.title)) {
                        HStack {
                            Image(systemName: "doc.text")
                                .font(.system(size: 16))
                                .foregroundColor(category.color)
                            
                            Text(item)
                                .font(.headline)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Guide Detail View
struct GuideDetailView: View {
    let title: String
    let category: String
    @Environment(\.openURL) private var openURL
    
    // Get guide content based on title
    var guideContent: GuideContent {
        return getGuideContent(for: title, category: category)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(title)
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                Text("Category: \(category)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                Divider()
                
                Text(guideContent.overview)
                    .padding(.horizontal)
                
                // Materials section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Materials Needed")
                        .font(.headline)
                        .padding(.top, 4)
                    
                    ForEach(guideContent.materials, id: \.self) { material in
                        HStack(alignment: .top) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .padding(.top, 6)
                            Text(material)
                        }
                    }
                    
                    Divider()
                }
                .padding(.horizontal)
                
                // Steps section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Step-by-Step Instructions")
                        .font(.headline)
                        .padding(.top, 4)
                    
                    ForEach(Array(guideContent.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top) {
                            Text("\(index + 1).")
                                .font(.headline)
                                .foregroundColor(.blue)
                                .frame(width: 25, alignment: .leading)
                            Text(step)
                        }
                        .padding(.vertical, 4)
                    }
                    
                    Divider()
                }
                .padding(.horizontal)
                
                // Tips section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Tips & Tricks")
                        .font(.headline)
                        .padding(.top, 4)
                    
                    ForEach(guideContent.tips, id: \.self) { tip in
                        HStack(alignment: .top) {
                            Image(systemName: "lightbulb.fill")
                                .foregroundColor(.yellow)
                            Text(tip)
                                .padding(.leading, 4)
                        }
                        .padding(.vertical, 2)
                    }
                    
                    Divider()
                }
                .padding(.horizontal)
                
                // Related resources
                if !guideContent.relatedLinks.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Related Resources")
                            .font(.headline)
                            .padding(.top, 4)
                        
                        ForEach(guideContent.relatedLinks, id: \.title) { link in
                            Button(action: {
                                if let url = URL(string: link.url) {
                                    openURL(url)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "link")
                                        .foregroundColor(.blue)
                                    Text(link.title)
                                        .underline()
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 40)
            }
            .padding(.vertical)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Helper function to get guide content based on title
    private func getGuideContent(for title: String, category: String) -> GuideContent {
        switch title {
        // Home Maintenance Guides
        case "HVAC Maintenance":
            return GuideContent(
                overview: "Regular HVAC maintenance ensures your system runs efficiently, extends its lifespan, and maintains good indoor air quality.",
                materials: ["Replacement air filters", "Screwdriver", "Vacuum with brush attachment", "Garden hose", "Fin comb (optional)"],
                steps: [
                    "Turn off power to your HVAC system at the breaker box.",
                    "Replace air filters every 1-3 months depending on usage and filter type.",
                    "Clean the outdoor condenser unit by removing debris and gently hosing it down.",
                    "Straighten any bent fins on the condenser using a fin comb.",
                    "Vacuum dust from vents and registers throughout your home.",
                    "Check thermostat operation and calibrate if necessary.",
                    "Schedule professional maintenance annually for a thorough inspection."
                ],
                tips: [
                    "Mark your calendar for regular filter changes.",
                    "Keep at least 2 feet of clearance around your outdoor unit.",
                    "Consider upgrading to a programmable thermostat to improve efficiency."
                ],
                relatedLinks: [
                    RelatedLink(title: "Energy Star HVAC Maintenance Guide", url: "https://www.energystar.gov/products/heating_cooling")
                ]
            )
            
        case "Plumbing Basics":
            return GuideContent(
                overview: "Understanding basic plumbing skills can help you handle minor issues and know when to call a professional.",
                materials: ["Adjustable wrench", "Pipe wrench", "Plunger", "Plumber's tape", "Bucket"],
                steps: [
                    "Learn how to shut off water at the main valve and at individual fixtures.",
                    "Fix a dripping faucet by replacing the washer or cartridge.",
                    "Clear a clogged drain using a plunger or drain snake.",
                    "Fix a running toilet by adjusting or replacing the flapper valve.",
                    "Seal threaded pipe connections with plumber's tape to prevent leaks."
                ],
                tips: [
                    "Always turn off the water before starting any plumbing repair.",
                    "Keep a bucket handy when working on pipes to catch water.",
                    "Take photos before disassembling anything to help with reassembly.",
                    "Avoid using chemical drain cleaners as they can damage pipes."
                ],
                relatedLinks: [
                    RelatedLink(title: "DIY Plumbing Repairs", url: "https://www.familyhandyman.com/plumbing/")
                ]
            )
            
        case "Electrical Safety":
            return GuideContent(
                overview: "Electrical work requires careful attention to safety procedures to prevent shocks, fires, and other hazards.",
                materials: ["Voltage tester", "Insulated screwdrivers", "Wire strippers", "Electrical tape", "Safety gloves"],
                steps: [
                    "Always turn off power at the circuit breaker before working on electrical systems.",
                    "Use a voltage tester to confirm power is off before touching any wires.",
                    "Learn to identify different wire types and their purposes (hot, neutral, ground).",
                    "Replace damaged cords and plugs immediately.",
                    "Install GFCI outlets in kitchens, bathrooms, and outdoor areas to prevent shocks."
                ],
                tips: [
                    "Never work on electrical systems when standing on wet surfaces.",
                    "Use proper wire nuts and connectors for all connections.",
                    "Don't overload circuits with too many high-wattage devices.",
                    "If you're unsure about a repair, consult a licensed electrician."
                ],
                relatedLinks: [
                    RelatedLink(title: "Electrical Safety Foundation", url: "https://www.esfi.org/")
                ]
            )
            
        case "Seasonal Checklist":
            return GuideContent(
                overview: "A seasonal home maintenance checklist helps you keep your home in good condition year-round and prevent costly repairs.",
                materials: ["Calendar or maintenance app", "Basic tool kit", "Ladder", "Flashlight", "Notebook for records"],
                steps: [
                    "Spring: Clean gutters, inspect roof, check AC system, test smoke detectors, clean dryer vent.",
                    "Summer: Check irrigation system, inspect deck/patio, clean outdoor furniture, check window/door seals.",
                    "Fall: Clean gutters again, inspect heating system, winterize outdoor faucets, clean chimney.",
                    "Winter: Check attic insulation, inspect for ice dams, test sump pump, check for drafts.",
                    "Year-round: Change HVAC filters, check for leaks, test safety devices, inspect foundation."
                ],
                tips: [
                    "Create calendar reminders for seasonal tasks.",
                    "Take photos of your home's systems when they're working properly for reference.",
                    "Keep a maintenance log with dates and notes about repairs.",
                    "Budget for both routine maintenance and unexpected repairs."
                ],
                relatedLinks: [
                    RelatedLink(title: "Home Maintenance Schedule", url: "https://www.houselogic.com/organize-maintain/home-maintenance-tips/")
                ]
            )
            
        // DIY Projects Guides
        case "Painting Tips":
            return GuideContent(
                overview: "Proper painting techniques can transform a room and create a professional-looking finish that lasts for years.",
                materials: ["Paint and primer", "Paintbrushes and rollers", "Paint trays", "Painter's tape", "Drop cloths", "Sandpaper", "Spackling compound"],
                steps: [
                    "Prepare the room by removing furniture or covering it with drop cloths.",
                    "Clean walls to remove dust and grime; repair any holes with spackling compound.",
                    "Apply painter's tape to trim, outlets, and edges for clean lines.",
                    "Prime the walls, especially when changing colors significantly.",
                    "Use the 'W' technique when rolling paint for even coverage.",
                    "Paint trim and edges with an angled brush before rolling larger areas.",
                    "Apply at least two coats, allowing proper drying time between coats."
                ],
                tips: [
                    "Test paint colors on a small area first and view in different lighting.",
                    "Paint from top to bottom: ceiling, walls, then trim.",
                    "Invest in quality brushes and rollers for better results.",
                    "Keep a 'wet edge' to avoid lap marks in the paint."
                ],
                relatedLinks: [
                    RelatedLink(title: "Interior Painting Techniques", url: "https://www.benjaminmoore.com/en-us/interior-exterior-paints-stains/how-to-advice/painting-101")
                ]
            )
            
        case "Basic Carpentry":
            return GuideContent(
                overview: "Learning basic carpentry skills allows you to tackle simple home projects, repairs, and improvements with confidence.",
                materials: ["Measuring tape", "Carpenter's square", "Hammer", "Screwdrivers", "Drill", "Saw", "Level", "Safety glasses"],
                steps: [
                    "Master accurate measuring and marking techniques.",
                    "Learn to use a level to ensure straight installations.",
                    "Practice proper hammering technique for driving nails.",
                    "Understand different types of screws and when to use them.",
                    "Learn basic sawing techniques for straight cuts.",
                    "Practice drilling pilot holes to prevent wood splitting.",
                    "Understand basic joinery methods for connecting wood pieces."
                ],
                tips: [
                    "Measure twice, cut once to avoid wasting materials.",
                    "Always wear safety glasses when working with tools.",
                    "Use clamps to hold pieces steady while working.",
                    "Start with simple projects to build your skills gradually."
                ],
                relatedLinks: [
                    RelatedLink(title: "Carpentry Basics for Beginners", url: "https://www.familyhandyman.com/list/carpentry-tips-and-techniques-for-beginners/")
                ]
            )
            
        // Organization Guides
        case "Closet Systems":
            return GuideContent(
                overview: "An organized closet system maximizes your storage space and makes it easier to find and access your belongings.",
                materials: ["Measuring tape", "Pencil and paper", "Shelving units or closet system kit", "Drill and screws", "Level", "Stud finder", "Hangers", "Storage bins"],
                steps: [
                    "Empty the closet completely and clean the space.",
                    "Measure the dimensions of your closet (width, depth, height).",
                    "Plan your system based on what you need to store (hanging clothes, folded items, shoes, etc.).",
                    "Install a combination of hanging rods at different heights for different types of clothing.",
                    "Add shelving for folded items and storage bins.",
                    "Include specialized storage for shoes, accessories, and seasonal items.",
                    "Organize items by category and frequency of use when returning them to the closet."
                ],
                tips: [
                    "Use matching hangers for a cleaner look and better organization.",
                    "Store seasonal items in less accessible areas.",
                    "Use the back of the door for additional storage with hooks or an over-door organizer.",
                    "Label bins and baskets to easily find items."
                ],
                relatedLinks: [
                    RelatedLink(title: "Closet Organization Ideas", url: "https://www.thespruce.com/closet-organization-ideas-4157296")
                ]
            )
            
        // Smart Home Guides
        case "Smart Lighting":
            return GuideContent(
                overview: "Smart lighting systems allow you to control your home's lighting remotely, set schedules, and create scenes for different activities and moods.",
                materials: ["Smart bulbs or switches", "Smart hub (for some systems)", "Smartphone or tablet", "Wi-Fi network", "Screwdriver (for switch installation)"],
                steps: [
                    "Choose between smart bulbs (easier installation) or smart switches (works with existing bulbs).",
                    "For bulbs: Simply replace existing bulbs with smart bulbs and follow app instructions to connect.",
                    "For switches: Turn off power at breaker, remove old switch, connect smart switch following wiring instructions, restore power.",
                    "Download the manufacturer's app and follow setup instructions to connect devices to your Wi-Fi.",
                    "Create rooms, scenes, and schedules in the app for automated lighting.",
                    "Connect to voice assistants like Alexa or Google Home for voice control if desired.",
                    "Set up routines like 'Good Morning' or 'Movie Time' that adjust multiple lights at once."
                ],
                tips: [
                    "Start with high-traffic areas like living rooms and kitchens.",
                    "Use motion sensors in hallways and bathrooms for hands-free lighting.",
                    "Create a 'vacation mode' that simulates occupancy when you're away.",
                    "Consider color-changing bulbs for entertainment areas and mood lighting."
                ],
                relatedLinks: [
                    RelatedLink(title: "Smart Lighting Guide", url: "https://www.smarthome.com/pages/smart-lighting-guide")
                ]
            )
            
        // Cleaning Guides
        case "Deep Cleaning":
            return GuideContent(
                overview: "A thorough deep cleaning removes built-up dirt, grime, and allergens from your home, improving both appearance and indoor air quality.",
                materials: ["All-purpose cleaner", "Glass cleaner", "Bathroom cleaner", "Vacuum with attachments", "Microfiber cloths", "Scrub brushes", "Mop", "Bucket", "Gloves"],
                steps: [
                    "Work from top to bottom: dust ceiling fans, light fixtures, and high shelves first.",
                    "Remove and wash curtains, throw pillow covers, and other fabric items.",
                    "Vacuum all upholstery, including under cushions and along seams.",
                    "Clean windows, including frames and sills, with glass cleaner.",
                    "Thoroughly clean kitchen appliances, including inside the oven and refrigerator.",
                    "Deep clean bathrooms, including grout lines and under fixtures.",
                    "Vacuum and mop all floors, getting into corners and under furniture.",
                    "Clean baseboards, door frames, and light switch plates."
                ],
                tips: [
                    "Break the job into sections or rooms to make it manageable.",
                    "Use a checklist to track progress and ensure nothing is missed.",
                    "Open windows while cleaning to improve ventilation.",
                    "Consider renting a carpet cleaner for thorough carpet cleaning."
                ],
                relatedLinks: [
                    RelatedLink(title: "Complete Home Deep Cleaning Guide", url: "https://www.goodhousekeeping.com/home/cleaning/tips/a24885/make-cleaning-easier/")
                ]
            )
            
        // Default content for other guides
        default:
            return GuideContent(
                overview: "This guide provides detailed information about \(title) in the \(category) category.",
                materials: ["Required tools and materials will be listed here", "Additional supplies as needed"],
                steps: [
                    "Step 1: Preparation and planning",
                    "Step 2: Gathering materials and tools",
                    "Step 3: Following the procedure carefully",
                    "Step 4: Checking your work",
                    "Step 5: Cleanup and maintenance"
                ],
                tips: [
                    "Always follow safety guidelines",
                    "Take your time to ensure quality results",
                    "Consider consulting a professional for complex tasks"
                ],
                relatedLinks: [
                    RelatedLink(title: "More information about \(title)", url: "https://www.homehero.app/guides/\(title.lowercased().replacingOccurrences(of: " ", with: "-"))")
                ]
            )
        }
    }
}

// Model for guide content
struct GuideContent {
    let overview: String
    let materials: [String]
    let steps: [String]
    let tips: [String]
    let relatedLinks: [RelatedLink]
}

// Model for related links
struct RelatedLink {
    let title: String
    let url: String
}

#Preview {
    BrowseView()
}
