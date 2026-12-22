import Foundation

/// A short field guide to one plate: nickname, motto, bird, capital, the
/// presidents born there, and a couple of factoids worth reading at a rest stop.
///
/// Foundation-only on purpose — this is data plus a lookup, so the Linux test
/// harness can check every entry without an iOS SDK. Sources: state birds and
/// mottos per Wikipedia's state-symbol lists; presidents are counted by the
/// state of birth (Andrew Jackson as South Carolina, as he considered himself).
struct StateFacts: Identifiable, Hashable {
    let code: String
    let nickname: String
    let motto: String
    /// Plain-English gloss for a motto that is not already English; "" if it is.
    let mottoTranslation: String
    let bird: String
    let capital: String
    /// Year of statehood, or the year the federal district was created for DC.
    let admitted: Int
    /// Presidents born in this state, oldest first.
    let presidents: [String]
    let factoids: [String]
    /// One sentence, for the top of the fact screen.
    let summary: String

    var id: String { code }

    var isDistrict: Bool { code == "DC" }

    /// "State since 1845" / "Federal district since 1790".
    var admissionText: String {
        isDistrict ? "Federal district since \(admitted)" : "State since \(admitted)"
    }

    var presidentText: String {
        if presidents.isEmpty { return "No U.S. president was born here." }
        if presidents.count == 1 { return "\(presidents[0]) was born here." }
        return "Presidents born here: \(presidents.joined(separator: ", "))."
    }
}

enum StateFactsCatalog {

    static func facts(for code: String) -> StateFacts? {
        byCode[code.uppercased()]
    }

    static var count: Int { all.count }

    private static let byCode: [String: StateFacts] =
        Dictionary(uniqueKeysWithValues: all.map { ($0.code, $0) })

    static let all: [StateFacts] = [

        // MARK: Northeast

        StateFacts(
            code: "CT",
            nickname: "The Constitution State",
            motto: "Qui transtulit sustinet",
            mottoTranslation: "He who transplanted still sustains",
            bird: "American robin",
            capital: "Hartford",
            admitted: 1788,
            presidents: ["George W. Bush"],
            factoids: [
                "Connecticut's Fundamental Orders of 1639 are often called the first written constitution in the Americas.",
                "The first phone book in the United States was printed in New Haven in 1878 — it had fifty names."
            ],
            summary: "A small, dense New England state of old mill towns, yacht harbours and insurance towers."
        ),

        StateFacts(
            code: "ME",
            nickname: "The Pine Tree State",
            motto: "Dirigo",
            mottoTranslation: "I direct",
            bird: "Chickadee",
            capital: "Augusta",
            admitted: 1820,
            presidents: [],
            factoids: [
                "Maine is the only state whose name has a single syllable.",
                "Its 3,500-mile coast is longer than California's, and it lands most of America's lobster."
            ],
            summary: "Forest, granite coast and lobster boats — the northeastern corner of the country."
        ),

        StateFacts(
            code: "MA",
            nickname: "The Bay State",
            motto: "Ense petit placidam sub libertate quietem",
            mottoTranslation: "By the sword we seek peace, but peace only under liberty",
            bird: "Black-capped chickadee",
            capital: "Boston",
            admitted: 1788,
            presidents: ["John Adams", "John Quincy Adams", "John F. Kennedy", "George H. W. Bush"],
            factoids: [
                "Basketball was invented in Springfield, Massachusetts, in 1891.",
                "The USS Constitution, launched in Boston in 1797, is the world's oldest commissioned warship still afloat."
            ],
            summary: "Where the country's oldest college, oldest park and loudest arguments about both live."
        ),

        StateFacts(
            code: "NH",
            nickname: "The Granite State",
            motto: "Live Free or Die",
            mottoTranslation: "",
            bird: "Purple finch",
            capital: "Concord",
            admitted: 1788,
            presidents: ["Franklin Pierce"],
            factoids: [
                "New Hampshire declared independence from Britain in January 1776 — six months before the Declaration.",
                "\"Live Free or Die\" has been printed on its licence plates since 1971."
            ],
            summary: "Granite hills, the White Mountains and a stubborn streak about taxes."
        ),

        StateFacts(
            code: "RI",
            nickname: "The Ocean State",
            motto: "Hope",
            mottoTranslation: "",
            bird: "Rhode Island Red",
            capital: "Providence",
            admitted: 1790,
            presidents: [],
            factoids: [
                "Rhode Island is the smallest state by area — you can drive across it in under an hour.",
                "Until 2020 its official name was the longest of any state: \"State of Rhode Island and Providence Plantations\"."
            ],
            summary: "America's smallest state, with more coastline per square mile than almost anywhere."
        ),

        StateFacts(
            code: "VT",
            nickname: "The Green Mountain State",
            motto: "Freedom and Unity",
            mottoTranslation: "",
            bird: "Hermit thrush",
            capital: "Montpelier",
            admitted: 1791,
            presidents: ["Chester A. Arthur", "Calvin Coolidge"],
            factoids: [
                "Vermont makes about half of America's maple syrup.",
                "Montpelier, with roughly 8,000 residents, is the least populous state capital in the country."
            ],
            summary: "Covered bridges, dairy farms and the only state capital without a McDonald's."
        ),

        StateFacts(
            code: "NJ",
            nickname: "The Garden State",
            motto: "Liberty and prosperity",
            mottoTranslation: "",
            bird: "Eastern goldfinch (American goldfinch)",
            capital: "Trenton",
            admitted: 1787,
            presidents: ["Grover Cleveland"],
            factoids: [
                "New Jersey is the most densely populated state in the country.",
                "The first drive-in movie theatre opened in Camden, New Jersey, in 1933."
            ],
            summary: "Turnpikes, diners and the Pine Barrens, packed into the most crowded square miles in America."
        ),

        StateFacts(
            code: "NY",
            nickname: "The Empire State",
            motto: "Excelsior",
            mottoTranslation: "Ever upward",
            bird: "Eastern bluebird",
            capital: "Albany",
            admitted: 1788,
            presidents: ["Martin Van Buren", "Millard Fillmore", "Theodore Roosevelt", "Franklin D. Roosevelt", "Donald Trump"],
            factoids: [
                "The Statue of Liberty arrived from France in 1886 as a gift marking the centennial of independence.",
                "New York City's subway has 472 stations — more than any other system in the world."
            ],
            summary: "From Manhattan's grid to the Adirondacks: one state holding a city and a wilderness."
        ),

        StateFacts(
            code: "PA",
            nickname: "The Keystone State",
            motto: "Virtue, liberty, and independence",
            mottoTranslation: "",
            bird: "Ruffed grouse (state game bird; no official state bird)",
            capital: "Harrisburg",
            admitted: 1787,
            presidents: ["James Buchanan", "Joe Biden"],
            factoids: [
                "Both the Declaration of Independence and the Constitution were signed in Philadelphia.",
                "Pennsylvania has the largest Amish population in the country."
            ],
            summary: "Philadelphia's brick streets, Pittsburgh's rivers and a lot of farmland in between."
        ),

        // MARK: Midwest

        StateFacts(
            code: "IL",
            nickname: "The Prairie State",
            motto: "State sovereignty, national union",
            mottoTranslation: "",
            bird: "Northern cardinal",
            capital: "Springfield",
            admitted: 1818,
            presidents: ["Ronald Reagan"],
            factoids: [
                "The world's first skyscraper, the ten-storey Home Insurance Building, rose in Chicago in 1885.",
                "Illinois has more miles of navigable inland waterway than any other state."
            ],
            summary: "Chicago's lakefront and the endless corn-and-soybean prairie that feeds it."
        ),

        StateFacts(
            code: "IN",
            nickname: "The Hoosier State",
            motto: "Crossroads of America",
            mottoTranslation: "",
            bird: "Northern cardinal",
            capital: "Indianapolis",
            admitted: 1816,
            presidents: [],
            factoids: [
                "The Indianapolis Motor Speedway, opened in 1909, hosts the Indy 500 — the largest single-day sporting event in the world.",
                "No U.S. president has been born in Indiana, though Benjamin Harrison ran from here."
            ],
            summary: "Flat, fast and crossroads-shaped — farm country with a race track in the middle."
        ),

        StateFacts(
            code: "MI",
            nickname: "The Great Lakes State",
            motto: "Si quaeris peninsulam amoenam circumspice",
            mottoTranslation: "If you seek a pleasant peninsula, look about you",
            bird: "American robin",
            capital: "Lansing",
            admitted: 1837,
            presidents: [],
            factoids: [
                "Michigan is the only state split into two peninsulas, and it touches four of the five Great Lakes.",
                "It has more lighthouses than any other state — over 120 of them."
            ],
            summary: "Two peninsulas, car plants and a shoreline longer than the entire Atlantic coast."
        ),

        StateFacts(
            code: "OH",
            nickname: "The Buckeye State",
            motto: "With God, all things are possible",
            mottoTranslation: "",
            bird: "Northern cardinal",
            capital: "Columbus",
            admitted: 1803,
            presidents: ["Ulysses S. Grant", "Rutherford B. Hayes", "James A. Garfield", "Benjamin Harrison", "William McKinley", "William Howard Taft", "Warren G. Harding"],
            factoids: [
                "Ohio is called the Mother of Presidents — seven were born here, second only to Virginia.",
                "The Wright brothers ran a bicycle shop in Dayton before flying at Kitty Hawk."
            ],
            summary: "Lake Erie industry, corn flats and a state that has decided seven presidencies."
        ),

        StateFacts(
            code: "WI",
            nickname: "The Badger State",
            motto: "Forward",
            mottoTranslation: "",
            bird: "American robin",
            capital: "Madison",
            admitted: 1848,
            presidents: [],
            factoids: [
                "Wisconsin makes more cheese than any other state — and more than most countries.",
                "The Republican Party was founded in Ripon, Wisconsin, in 1854."
            ],
            summary: "Dairy barns, lake country and a long tradition of loud politics."
        ),

        StateFacts(
            code: "IA",
            nickname: "The Hawkeye State",
            motto: "Our liberties we prize and our rights we will maintain",
            mottoTranslation: "",
            bird: "Eastern goldfinch (American goldfinch)",
            capital: "Des Moines",
            admitted: 1846,
            presidents: ["Herbert Hoover"],
            factoids: [
                "Iowa has far more pigs than people — roughly seven hogs for every resident.",
                "Its east and west borders are both rivers, the Mississippi and the Missouri."
            ],
            summary: "Some of the deepest topsoil on earth, and the first stop of every presidential campaign."
        ),

        StateFacts(
            code: "KS",
            nickname: "The Sunflower State",
            motto: "Ad astra per aspera",
            mottoTranslation: "To the stars through difficulties",
            bird: "Western meadowlark",
            capital: "Topeka",
            admitted: 1861,
            presidents: [],
            factoids: [
                "The geographic centre of the 48 contiguous states is near Lebanon, Kansas.",
                "The first Pizza Hut opened in Wichita in 1958."
            ],
            summary: "Wheat, wind and the middle of everything — the exact centre of the lower 48."
        ),

        StateFacts(
            code: "MN",
            nickname: "The North Star State",
            motto: "L'Étoile du Nord",
            mottoTranslation: "The star of the North",
            bird: "Common loon",
            capital: "Saint Paul",
            admitted: 1858,
            presidents: [],
            factoids: [
                "The Mississippi River starts at Lake Itasca in northern Minnesota.",
                "Minnesota has more shoreline than California, Florida and Hawaii combined, thanks to its 10,000-plus lakes."
            ],
            summary: "Ten thousand lakes, iron ranges and the headwaters of the Mississippi."
        ),

        StateFacts(
            code: "MO",
            nickname: "The Show Me State",
            motto: "Salus populi suprema lex esto",
            mottoTranslation: "The welfare of the people shall be the supreme law",
            bird: "Eastern bluebird",
            capital: "Jefferson City",
            admitted: 1821,
            presidents: ["Harry S. Truman"],
            factoids: [
                "The Gateway Arch in St. Louis, 630 feet tall, is the tallest man-made monument in the country.",
                "Missouri is nicknamed the Cave State — more than 7,500 caves have been found so far."
            ],
            summary: "Two great rivers, one great arch, and a state that asks you to prove it."
        ),

        StateFacts(
            code: "NE",
            nickname: "The Cornhusker State",
            motto: "Equality before the law",
            mottoTranslation: "",
            bird: "Western meadowlark",
            capital: "Lincoln",
            admitted: 1867,
            presidents: ["Gerald Ford"],
            factoids: [
                "Nebraska has more miles of river than any other state.",
                "Kool-Aid was invented in Hastings, Nebraska, in 1927."
            ],
            summary: "Sandhill crane country: wide rivers, corn and the only unicameral legislature in the country."
        ),

        StateFacts(
            code: "ND",
            nickname: "The Peace Garden State",
            motto: "Liberty and union, now and forever, one and inseparable",
            mottoTranslation: "",
            bird: "Western meadowlark",
            capital: "Bismarck",
            admitted: 1889,
            presidents: [],
            factoids: [
                "The geographic centre of North America is traditionally placed near Rugby, North Dakota.",
                "North Dakota is one of the least visited states — and the least forested."
            ],
            summary: "Empty prairie, oil wells and the quietest corner of the lower 48."
        ),

        StateFacts(
            code: "SD",
            nickname: "The Mount Rushmore State",
            motto: "Under God the people rule",
            mottoTranslation: "",
            bird: "Ring-necked pheasant",
            capital: "Pierre",
            admitted: 1889,
            presidents: [],
            factoids: [
                "Mount Rushmore's four faces were carved into the Black Hills between 1927 and 1941.",
                "Wind Cave is one of the longest cave systems in the world, with over 150 miles mapped."
            ],
            summary: "Black Hills, buffalo and a granite mountain with four presidents on it."
        ),

        // MARK: South

        StateFacts(
            code: "DE",
            nickname: "The First State",
            motto: "Liberty and independence",
            mottoTranslation: "",
            bird: "Blue Hen Chicken",
            capital: "Dover",
            admitted: 1787,
            presidents: [],
            factoids: [
                "Delaware ratified the Constitution first, in December 1787, which is why it is the First State.",
                "It has no sales tax, and more than half of America's public companies are legally registered here."
            ],
            summary: "Small, flat and first: a corporate filing cabinet with beaches attached."
        ),

        StateFacts(
            code: "FL",
            nickname: "The Sunshine State",
            motto: "In God We Trust",
            mottoTranslation: "",
            bird: "Northern mockingbird",
            capital: "Tallahassee",
            admitted: 1845,
            presidents: [],
            factoids: [
                "Florida is the only place on earth where alligators and crocodiles live side by side in the wild.",
                "Key West is closer to Havana, Cuba, than it is to Miami."
            ],
            summary: "Swamps, springs, theme parks and a coastline that never quite ends."
        ),

        StateFacts(
            code: "GA",
            nickname: "The Peach State",
            motto: "Wisdom, Justice, Moderation",
            mottoTranslation: "",
            bird: "Brown thrasher",
            capital: "Atlanta",
            admitted: 1788,
            presidents: ["Jimmy Carter"],
            factoids: [
                "Georgia is the largest state east of the Mississippi by land area.",
                "Coca-Cola was created in Atlanta in 1886 and sold for five cents a glass."
            ],
            summary: "Peach orchards, peanut fields and Atlanta's sprawl between the mountains and the sea."
        ),

        StateFacts(
            code: "MD",
            nickname: "The Old Line State",
            motto: "Fatti maschi, parole femine",
            mottoTranslation: "Strong deeds, gentle words",
            bird: "Baltimore oriole",
            capital: "Annapolis",
            admitted: 1788,
            presidents: [],
            factoids: [
                "Jousting has been Maryland's official state sport since 1962 — the first state to name one.",
                "The Chesapeake Bay produces more blue crabs than anywhere else in the country."
            ],
            summary: "A state shaped like the Chesapeake: water everywhere, with Baltimore at the elbow."
        ),

        StateFacts(
            code: "NC",
            nickname: "The Tar Heel State",
            motto: "Esse quam videri",
            mottoTranslation: "To be, rather than to seem",
            bird: "Northern cardinal",
            capital: "Raleigh",
            admitted: 1789,
            presidents: ["James K. Polk", "Andrew Johnson"],
            factoids: [
                "The Wright brothers made the first powered flight at Kitty Hawk, North Carolina, in 1903.",
                "North Carolina grows more sweet potatoes than any other state."
            ],
            summary: "From Atlantic beaches to the Blue Ridge, with tobacco, textiles and research parks between."
        ),

        StateFacts(
            code: "SC",
            nickname: "The Palmetto State",
            motto: "Dum spiro spero",
            mottoTranslation: "While I breathe, I hope",
            bird: "Carolina wren",
            capital: "Columbia",
            admitted: 1788,
            presidents: ["Andrew Jackson"],
            factoids: [
                "South Carolina is the only state that grows tea commercially.",
                "It has two state mottos, both Latin, and both on the state seal: \"While I breathe, I hope\" and \"Prepared in mind and resources\"."
            ],
            summary: "Lowcountry marsh, palmetto trees and the first shots of the Civil War."
        ),

        StateFacts(
            code: "VA",
            nickname: "The Old Dominion",
            motto: "Sic semper tyrannis",
            mottoTranslation: "Thus always to tyrants",
            bird: "Northern cardinal",
            capital: "Richmond",
            admitted: 1788,
            presidents: ["George Washington", "Thomas Jefferson", "James Madison", "James Monroe", "William Henry Harrison", "John Tyler", "Zachary Taylor", "Woodrow Wilson"],
            factoids: [
                "Virginia is the Mother of Presidents: eight were born here, more than any other state.",
                "Four of the first five presidents came from Virginia — the \"Virginia dynasty\"."
            ],
            summary: "Tidewater plantations, Shenandoah ridges and the birth state of eight presidents."
        ),

        StateFacts(
            code: "WV",
            nickname: "The Mountain State",
            motto: "Montani semper liberi",
            mottoTranslation: "Mountaineers are always free",
            bird: "Northern cardinal",
            capital: "Charleston",
            admitted: 1863,
            presidents: [],
            factoids: [
                "West Virginia was created in 1863 when it split from Virginia during the Civil War — the only state formed that way.",
                "It lies entirely within the Appalachian Mountain region, and coal built most of its towns."
            ],
            summary: "Ridge after ridge of Appalachia, with rivers cutting the only flat ground."
        ),

        StateFacts(
            code: "AL",
            nickname: "The Yellowhammer State",
            motto: "Audemus jura nostra defendere",
            mottoTranslation: "We dare maintain our rights",
            bird: "Yellowhammer (northern flicker)",
            capital: "Montgomery",
            admitted: 1819,
            presidents: [],
            factoids: [
                "The Saturn V rockets that carried astronauts to the Moon were designed at Huntsville, Alabama.",
                "Alabama is the only state that has the yellowhammer as its official bird — and the name is also a nickname for its people."
            ],
            summary: "Cotton fields, the Tennessee Valley and a rocket centre in the north."
        ),

        StateFacts(
            code: "KY",
            nickname: "The Bluegrass State",
            motto: "United we stand, divided we fall",
            mottoTranslation: "",
            bird: "Northern cardinal",
            capital: "Frankfort",
            admitted: 1792,
            presidents: ["Abraham Lincoln"],
            factoids: [
                "Mammoth Cave, with more than 400 mapped miles, is the longest known cave system in the world.",
                "Kentucky was the first state to adopt a state bird, in 1926."
            ],
            summary: "Horse farms on bluegrass limestone, with cave country underneath."
        ),

        StateFacts(
            code: "MS",
            nickname: "The Magnolia State",
            motto: "Virtute et armis",
            mottoTranslation: "By valor and arms",
            bird: "Northern mockingbird",
            capital: "Jackson",
            admitted: 1817,
            presidents: [],
            factoids: [
                "Mississippi's state flower and state tree are both magnolias.",
                "The blues took their modern shape in the Mississippi Delta, around Clarksdale and Dockery Farms."
            ],
            summary: "Delta flatland, piney woods and the birthplace of the blues."
        ),

        StateFacts(
            code: "TN",
            nickname: "The Volunteer State",
            motto: "Agriculture and Commerce",
            mottoTranslation: "",
            bird: "Northern mockingbird",
            capital: "Nashville",
            admitted: 1796,
            presidents: [],
            factoids: [
                "Tennessee borders eight states, tying Missouri for the most of any state.",
                "Nashville's Grand Ole Opry began in 1925 and is the longest-running radio broadcast in the country."
            ],
            summary: "Smoky Mountains to the east, the Mississippi to the west, music in the middle."
        ),

        StateFacts(
            code: "AR",
            nickname: "The Natural State",
            motto: "Regnat populus",
            mottoTranslation: "The people rule",
            bird: "Northern mockingbird",
            capital: "Little Rock",
            admitted: 1836,
            presidents: ["Bill Clinton"],
            factoids: [
                "Crater of Diamonds State Park is the only public diamond mine in the country — you keep what you find.",
                "Hot Springs National Park protects bathhouses that were serving visitors decades before Yellowstone existed."
            ],
            summary: "Ozark hills and Delta cotton, with hot springs and diamonds in the ground."
        ),

        StateFacts(
            code: "LA",
            nickname: "The Pelican State",
            motto: "Union, justice, confidence",
            mottoTranslation: "",
            bird: "Eastern brown pelican",
            capital: "Baton Rouge",
            admitted: 1812,
            presidents: [],
            factoids: [
                "Louisiana is the only state divided into parishes rather than counties.",
                "New Orleans sits largely below sea level and is ringed by levees holding back the Mississippi."
            ],
            summary: "Bayou country, sugar cane and a city that invented its own music, food and calendar."
        ),

        StateFacts(
            code: "OK",
            nickname: "The Sooner State",
            motto: "Labor omnia vincit",
            mottoTranslation: "Labor conquers all things",
            bird: "Scissor-tailed flycatcher",
            capital: "Oklahoma City",
            admitted: 1907,
            presidents: [],
            factoids: [
                "The parking meter was invented in Oklahoma City in 1935.",
                "Oklahoma has more man-made lakes than any other state — over 200 of them."
            ],
            summary: "Red dirt, oil derricks and the old Indian Territory, opened to settlement in a single day."
        ),

        StateFacts(
            code: "TX",
            nickname: "The Lone Star State",
            motto: "Friendship",
            mottoTranslation: "",
            bird: "Northern mockingbird",
            capital: "Austin",
            admitted: 1845,
            presidents: ["Dwight D. Eisenhower", "Lyndon B. Johnson"],
            factoids: [
                "Texas was an independent republic from 1836 to 1845, with its own president, currency and army.",
                "At over 268,000 square miles it is the largest state in the lower 48 — Alaska is more than twice its size."
            ],
            summary: "Hill Country, Gulf coast, Panhandle plains and nine years as its own country."
        ),

        // MARK: West

        StateFacts(
            code: "AZ",
            nickname: "The Grand Canyon State",
            motto: "Ditat Deus",
            mottoTranslation: "God enriches",
            bird: "Cactus wren",
            capital: "Phoenix",
            admitted: 1912,
            presidents: [],
            factoids: [
                "Arizona does not observe daylight saving time — except on the Navajo Nation, which does.",
                "The Grand Canyon is 277 miles long and up to 18 miles wide."
            ],
            summary: "Desert, saguaro and a canyon that takes a whole day just to look at."
        ),

        StateFacts(
            code: "CO",
            nickname: "The Centennial State",
            motto: "Nil sine numine",
            mottoTranslation: "Nothing without providence",
            bird: "Lark bunting",
            capital: "Denver",
            admitted: 1876,
            presidents: [],
            factoids: [
                "Colorado has 58 peaks above 14,000 feet — more than any other state in the lower 48.",
                "It is the only state whose borders are all straight lines and latitude/longitude arcs."
            ],
            summary: "Fourteeners, ski towns and the highest average elevation in the country."
        ),

        StateFacts(
            code: "ID",
            nickname: "The Gem State",
            motto: "Esto perpetua",
            mottoTranslation: "Let it be perpetual",
            bird: "Mountain bluebird",
            capital: "Boise",
            admitted: 1890,
            presidents: [],
            factoids: [
                "Hells Canyon on the Snake River is the deepest river gorge in North America.",
                "Idaho grows about a third of America's potatoes."
            ],
            summary: "River canyons, lava plains and potatoes, with mountains at both ends."
        ),

        StateFacts(
            code: "MT",
            nickname: "The Treasure State",
            motto: "Oro y plata",
            mottoTranslation: "Gold and silver",
            bird: "Western meadowlark",
            capital: "Helena",
            admitted: 1889,
            presidents: [],
            factoids: [
                "Montana has more cattle than people — roughly two cows for every resident.",
                "It is the only state whose name comes from a Spanish word: montaña, mountain."
            ],
            summary: "Big Sky: cattle ranches, the Rocky Mountain front and the least crowded miles in the lower 48."
        ),

        StateFacts(
            code: "NV",
            nickname: "The Silver State",
            motto: "All for Our Country",
            mottoTranslation: "",
            bird: "Mountain bluebird",
            capital: "Carson City",
            admitted: 1864,
            presidents: [],
            factoids: [
                "Nevada is the driest state in the country, and the most mountainous of the lower 48.",
                "It was rushed into statehood in 1864 to help pass the Thirteenth Amendment — the telegram cost $4,303 to send."
            ],
            summary: "Basin-and-range desert, silver camps and a city built on neon."
        ),

        StateFacts(
            code: "NM",
            nickname: "The Land of Enchantment",
            motto: "Crescit eundo",
            mottoTranslation: "It grows as it goes",
            bird: "Greater roadrunner",
            capital: "Santa Fe",
            admitted: 1912,
            presidents: [],
            factoids: [
                "Santa Fe, at 7,199 feet, is the highest state capital in the United States.",
                "White Sands is the largest gypsum dune field on earth."
            ],
            summary: "Adobe towns, desert basins and a capital older than the Mayflower."
        ),

        StateFacts(
            code: "UT",
            nickname: "The Beehive State",
            motto: "Industry",
            mottoTranslation: "",
            bird: "California gull",
            capital: "Salt Lake City",
            admitted: 1896,
            presidents: [],
            factoids: [
                "The Great Salt Lake is the largest saltwater lake in the Western Hemisphere.",
                "Bingham Canyon mine, near Salt Lake City, is one of the largest man-made excavations on earth."
            ],
            summary: "Red rock arches, salt flats and the Wasatch front where most of the state lives."
        ),

        StateFacts(
            code: "WY",
            nickname: "The Equality State",
            motto: "Equal Rights",
            mottoTranslation: "",
            bird: "Western meadowlark",
            capital: "Cheyenne",
            admitted: 1890,
            presidents: [],
            factoids: [
                "Wyoming granted women the right to vote in 1869, the first territory or state to do so.",
                "It is the least populous state, and most of Yellowstone — the world's first national park — sits inside it."
            ],
            summary: "High plains, geysers and more pronghorn than people."
        ),

        StateFacts(
            code: "AK",
            nickname: "The Last Frontier",
            motto: "North to the Future",
            mottoTranslation: "",
            bird: "Willow ptarmigan",
            capital: "Juneau",
            admitted: 1959,
            presidents: [],
            factoids: [
                "Alaska is more than twice the size of Texas, and has more coastline than all the other states combined.",
                "The United States bought Alaska from Russia in 1867 for $7.2 million — about two cents an acre."
            ],
            summary: "Tundra, tidewater glaciers and the only state that is mostly wilderness."
        ),

        StateFacts(
            code: "CA",
            nickname: "The Golden State",
            motto: "Eureka",
            mottoTranslation: "I have found it",
            bird: "California quail",
            capital: "Sacramento",
            admitted: 1850,
            presidents: ["Richard Nixon"],
            factoids: [
                "Death Valley holds the highest air temperature ever reliably recorded on earth: 134°F in 1913.",
                "California has the largest population and the highest agricultural output of any state."
            ],
            summary: "Coast, desert, redwoods and the Central Valley that feeds a good share of the country."
        ),

        StateFacts(
            code: "HI",
            nickname: "The Aloha State",
            motto: "Ua mau ke ea o ka ʻāina i ka pono",
            mottoTranslation: "The life of the land is perpetuated in righteousness",
            bird: "Nene (Hawaiian goose)",
            capital: "Honolulu",
            admitted: 1959,
            presidents: ["Barack Obama"],
            factoids: [
                "Hawaii is the only state made up entirely of islands, and the only one in the tropics.",
                "It is the only state that grows coffee commercially, and it has its own language and time zone."
            ],
            summary: "Eight main islands, two volcanoes and a monarchy that ended in 1893."
        ),

        StateFacts(
            code: "OR",
            nickname: "The Beaver State",
            motto: "Alis volat propriis",
            mottoTranslation: "She flies with her own wings",
            bird: "Western meadowlark (state songbird)",
            capital: "Salem",
            admitted: 1859,
            presidents: [],
            factoids: [
                "Crater Lake, at 1,943 feet deep, is the deepest lake in the United States.",
                "Oregon is the only state whose flag is different on each side."
            ],
            summary: "Rain forest on the coast, volcano peaks inland and high desert in the east."
        ),

        StateFacts(
            code: "WA",
            nickname: "The Evergreen State",
            motto: "Alki",
            mottoTranslation: "By and by",
            bird: "Willow goldfinch (American goldfinch)",
            capital: "Olympia",
            admitted: 1889,
            presidents: [],
            factoids: [
                "Washington is the only state named after a president.",
                "Mount St. Helens lost about 1,300 feet of its summit when it erupted in 1980."
            ],
            summary: "Douglas fir, salmon rivers and a volcano that blew its top in living memory."
        ),

        // MARK: Federal district

        StateFacts(
            code: "DC",
            nickname: "The Nation's Capital",
            motto: "Justitia Omnibus",
            mottoTranslation: "Justice for all",
            bird: "Wood thrush",
            capital: "Washington",
            admitted: 1790,
            presidents: [],
            factoids: [
                "The District of Columbia is not a state, so its residents have no voting member of Congress.",
                "It has a bigger population than Vermont or Wyoming, and the most monuments per square mile in the country."
            ],
            summary: "A ten-mile square of government buildings, museums and monuments on the Potomac."
        ),
    ]
}
