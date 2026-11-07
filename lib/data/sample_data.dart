import '../models/marketplace_item.dart';
import '../models/chat_message.dart';

const sampleItems = <MarketplaceItem>[
  MarketplaceItem(name: 'P.E. Uniform', category: 'Uniforms', price: 350, condition: 'Used - Good', seller: 'Kyle', description: 'Complete P.E. uniform, still in good condition.', detail: 'Size: Medium'),
  MarketplaceItem(name: 'Programming Book', category: 'Books', price: 150, condition: 'Used - Good', seller: 'Andrea', description: 'A useful reference book for programming students.', detail: 'Edition: 2nd Edition'),
  MarketplaceItem(name: 'Scientific Calculator', category: 'Calculators', price: 450, condition: 'Used - Like New', seller: 'Mark', description: 'Working scientific calculator.', detail: 'All buttons functional'),
  MarketplaceItem(name: 'College Uniform', category: 'Uniforms', price: 280, condition: 'Used - Good', seller: 'Jessa', description: 'Clean college uniform.', detail: 'Size: Small'),
  MarketplaceItem(name: 'Database Systems Book', category: 'Books', price: 200, condition: 'Used - Good', seller: 'Paolo', description: 'No missing pages. Minor marks on cover.', detail: 'Subject: Database Systems'),
  MarketplaceItem(name: 'Basic Calculator', category: 'Calculators', price: 120, condition: 'Used - Good', seller: 'Mia', description: 'Basic calculator for school activities.', detail: 'Color: Black'),
];

const sampleMessages = <ChatMessage>[
  ChatMessage(text: 'Hi! Is the P.E. uniform available?', time: '10:20 AM', isMe: false),
  ChatMessage(text: 'Yes, size Medium.', time: '10:22 AM', isMe: true),
  ChatMessage(text: 'Can we meet at school?', time: '10:23 AM', isMe: false),
  ChatMessage(text: 'Sure, at the library.', time: '10:25 AM', isMe: true),
];
