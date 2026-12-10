import '../models/marketplace_item.dart';
import '../models/chat_message.dart';

const sampleItems = <MarketplaceItem>[
  MarketplaceItem(
    name: 'P.E. Uniform', category: 'Uniforms', price: 350,
    condition: 'Used - Good', seller: 'Kyle', detail: 'Size: Medium',
    description: 'Complete P.E. uniform, still in good condition.',
    imageAsset: 'assets/images/pe_uniform.png',
  ),
  MarketplaceItem(
    name: 'General Physics', category: 'Books', price: 150,
    condition: 'Used - Good', seller: 'Andrea', detail: 'Paperback',
    description: 'General Physics textbook for students.',
    imageAsset: 'assets/images/physics_book.png',
  ),
  MarketplaceItem(
    name: 'Scientific Calculator', category: 'Calculators', price: 700,
    condition: 'Used - Good', seller: 'Mark', detail: 'Scientific calculator',
    description: 'Working scientific calculator. All buttons are functional.',
    imageAsset: 'assets/images/calculator.png',
  ),
  MarketplaceItem(
    name: 'College Uniform', category: 'Uniforms', price: 280,
    condition: 'Used - Good', seller: 'Jessa', detail: 'Size: Small',
    description: 'Clean college uniform for sale.',
    imageAsset: 'assets/images/pe_uniform.png',
  ),
  MarketplaceItem(
    name: 'Database Systems Book', category: 'Books', price: 200,
    condition: 'Used - Good', seller: 'Paolo', detail: 'Database Systems',
    description: 'No missing pages. Minor marks on the cover.',
    imageAsset: 'assets/images/physics_book.png',
  ),
  MarketplaceItem(
    name: 'Basic Calculator', category: 'Calculators', price: 120,
    condition: 'Used - Good', seller: 'Mia', detail: 'Black',
    description: 'Basic calculator for everyday school activities.',
    imageAsset: 'assets/images/calculator.png',
  ),
];

const sampleMessages = <ChatMessage>[
  ChatMessage(text: 'Hi! Is the P.E. uniform available?', time: '10:20 AM', isMe: false),
  ChatMessage(text: 'Yes, size Medium.', time: '10:22 AM', isMe: true),
  ChatMessage(text: 'Can we meet at school?', time: '10:23 AM', isMe: false),
  ChatMessage(text: 'Sure, at the library.', time: '10:25 AM', isMe: true),
];
